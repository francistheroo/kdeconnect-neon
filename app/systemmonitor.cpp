#include "systemmonitor.h"

#include <QDir>
#include <QFile>
#include <QStorageInfo>
#include <QTextStream>
#include <QRegularExpression>
#include <QVariantMap>
#include <algorithm>

static QString readText(const QString &path)
{
    QFile file(path);
    if (!file.open(QIODevice::ReadOnly | QIODevice::Text))
        return {};
    return QString::fromLatin1(file.readAll()).trimmed();
}

static QString formatGiB(quint64 bytes)
{
    return QString::number(bytes / 1073741824.0, 'f', 1) + QStringLiteral(" GiB");
}

SystemMonitor::SystemMonitor(QObject *parent)
    : QObject(parent)
{
    m_elapsed.start();

    QTimer *timer = new QTimer(this);
    connect(timer, &QTimer::timeout, this, &SystemMonitor::sample);
    timer->start(2000);

    sample();
}

double SystemMonitor::cpuUsage() const { return m_cpuUsage; }
double SystemMonitor::memoryUsage() const { return m_memoryUsage; }
QString SystemMonitor::memoryUsed() const { return m_memoryUsed; }
QString SystemMonitor::memoryTotal() const { return m_memoryTotal; }
double SystemMonitor::diskUsage() const { return m_diskUsage; }
QString SystemMonitor::diskUsed() const { return m_diskUsed; }
QString SystemMonitor::diskTotal() const { return m_diskTotal; }
double SystemMonitor::cpuTemperature() const { return m_cpuTemperature; }
QVariantList SystemMonitor::coreTemperatures() const { return m_coreTemperatures; }
double SystemMonitor::cpuFrequencyMHz() const { return m_cpuFrequencyMHz; }
double SystemMonitor::downloadKbps() const { return m_downloadKbps; }
double SystemMonitor::uploadKbps() const { return m_uploadKbps; }

void SystemMonitor::sample()
{
#ifdef Q_OS_LINUX
    // CPU usage from /proc/stat
    const QString cpuLine = readText(QStringLiteral("/proc/stat")).section(QLatin1Char('\n'), 0, 0);
    const QStringList cpuFields = cpuLine.split(
        QRegularExpression(QStringLiteral("\\s+")), Qt::SkipEmptyParts);

    if (cpuFields.size() >= 5 && cpuFields[0] == QStringLiteral("cpu")) {
        quint64 total = 0;
        for (int i = 1; i < cpuFields.size(); ++i)
            total += cpuFields[i].toULongLong();

        const quint64 idle =
            cpuFields[4].toULongLong()
            + (cpuFields.size() > 5 ? cpuFields[5].toULongLong() : 0);

        if (m_previousCpuTotal && total > m_previousCpuTotal) {
            const quint64 totalDelta = total - m_previousCpuTotal;
            const quint64 idleDelta = idle - m_previousCpuIdle;
            m_cpuUsage = 100.0 * (1.0 - double(idleDelta) / totalDelta);
            m_cpuUsage = std::clamp(m_cpuUsage, 0.0, 100.0);
        }

        m_previousCpuTotal = total;
        m_previousCpuIdle = idle;
    }

    // Memory information from /proc/meminfo
    const QString memInfo = readText(QStringLiteral("/proc/meminfo"));
    quint64 totalMemory = 0;
    quint64 availableMemory = 0;

    for (const QString &line : memInfo.split(QLatin1Char('\n'))) {
        const QStringList fields = line.split(
            QRegularExpression(QStringLiteral("\\s+")), Qt::SkipEmptyParts);

        if (fields.size() < 2)
            continue;

        if (fields[0] == QStringLiteral("MemTotal:"))
            totalMemory = fields[1].toULongLong() * 1024;
        else if (fields[0] == QStringLiteral("MemAvailable:"))
            availableMemory = fields[1].toULongLong() * 1024;
    }

    if (totalMemory > 0) {
        const quint64 used = totalMemory - std::min(totalMemory, availableMemory);
        m_memoryUsage = 100.0 * double(used) / totalMemory;
        m_memoryUsed = formatGiB(used);
        m_memoryTotal = formatGiB(totalMemory);
    }

    // Root filesystem usage
    QStorageInfo storage(QStorageInfo::root());
    storage.refresh();

    if (storage.isValid() && storage.bytesTotal() > 0) {
        const quint64 total = storage.bytesTotal();
        const quint64 available = storage.bytesAvailable();
        const quint64 used = total - std::min(total, available);

        m_diskUsage = 100.0 * double(used) / total;
        m_diskUsed = formatGiB(used);
        m_diskTotal = formatGiB(total);
    }

    // CPU temperature and individual core temperatures
    m_cpuTemperature = -1;
    m_coreTemperatures.clear();

    const QDir hwmon(QStringLiteral("/sys/class/hwmon"));
    for (const QString &sensor : hwmon.entryList(
             QDir::Dirs | QDir::NoDotAndDotDot)) {

        const QString base = hwmon.filePath(sensor);
        if (readText(base + QStringLiteral("/name")) != QStringLiteral("coretemp"))
            continue;

        const QDir sensorDir(base);
        const QStringList inputs =
            sensorDir.entryList(QStringList{QStringLiteral("temp*_input")}, QDir::Files);

        for (const QString &input : inputs) {
            const QString inputPath = base + QStringLiteral("/") + input;
            const QString labelPath =
                inputPath.left(inputPath.size() - 6) + QStringLiteral("_label");

            bool ok = false;
            const double temperature =
                readText(inputPath).toDouble(&ok) / 1000.0;

            if (!ok)
                continue;

            QString label = readText(labelPath);
            if (label.isEmpty())
                label = input;

            if (label.startsWith(QStringLiteral("Package"))) {
                m_cpuTemperature = temperature;
            } else if (label.startsWith(QStringLiteral("Core"))) {
                m_coreTemperatures.append(QVariantMap{
                    {QStringLiteral("label"), label},
                    {QStringLiteral("temperature"), temperature}
                });
            }
        }
    }

    // CPU frequency in MHz
    bool frequencyOk = false;
    const double frequency =
        readText(QStringLiteral("/sys/devices/system/cpu/cpu0/cpufreq/scaling_cur_freq"))
            .toDouble(&frequencyOk);

    if (frequencyOk)
        m_cpuFrequencyMHz = frequency / 1000.0;

    // Network throughput from /proc/net/dev
    quint64 rx = 0;
    quint64 tx = 0;

    const QString networkInfo = readText(QStringLiteral("/proc/net/dev"));
    const QStringList networkLines = networkInfo.split(QLatin1Char('\n'));

    for (int i = 2; i < networkLines.size(); ++i) {
        const QString line = networkLines[i];
        const int colon = line.indexOf(QLatin1Char(':'));

        if (colon < 0)
            continue;

        const QString interfaceName = line.left(colon).trimmed();
        if (interfaceName == QStringLiteral("lo"))
            continue;

        const QStringList fields = line.mid(colon + 1).split(
            QRegularExpression(QStringLiteral("\\s+")), Qt::SkipEmptyParts);

        if (fields.size() < 9)
            continue;

        rx += fields[0].toULongLong();
        tx += fields[8].toULongLong();
    }

    const qint64 elapsedMs = m_elapsed.restart();

    if (elapsedMs > 0 && m_previousRx > 0) {
        const double seconds = elapsedMs / 1000.0;
        m_downloadKbps = (rx - m_previousRx) / 1024.0 / seconds;
        m_uploadKbps = (tx - m_previousTx) / 1024.0 / seconds;
    }

    m_previousRx = rx;
    m_previousTx = tx;
#endif

    Q_EMIT updated();
}
