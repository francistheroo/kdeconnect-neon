#pragma once

#include <QObject>
#include <QVariantList>
#include <QString>
#include <QTimer>
#include <QElapsedTimer>

class SystemMonitor : public QObject
{
    Q_OBJECT

    Q_PROPERTY(double cpuUsage READ cpuUsage NOTIFY updated)
    Q_PROPERTY(double memoryUsage READ memoryUsage NOTIFY updated)
    Q_PROPERTY(QString memoryUsed READ memoryUsed NOTIFY updated)
    Q_PROPERTY(QString memoryTotal READ memoryTotal NOTIFY updated)
    Q_PROPERTY(double diskUsage READ diskUsage NOTIFY updated)
    Q_PROPERTY(QString diskUsed READ diskUsed NOTIFY updated)
    Q_PROPERTY(QString diskTotal READ diskTotal NOTIFY updated)
    Q_PROPERTY(double cpuTemperature READ cpuTemperature NOTIFY updated)
    Q_PROPERTY(QVariantList coreTemperatures READ coreTemperatures NOTIFY updated)
    Q_PROPERTY(double cpuFrequencyMHz READ cpuFrequencyMHz NOTIFY updated)
    Q_PROPERTY(double downloadKbps READ downloadKbps NOTIFY updated)
    Q_PROPERTY(double uploadKbps READ uploadKbps NOTIFY updated)

public:
    explicit SystemMonitor(QObject *parent = nullptr);

    double cpuUsage() const;
    double memoryUsage() const;
    QString memoryUsed() const;
    QString memoryTotal() const;
    double diskUsage() const;
    QString diskUsed() const;
    QString diskTotal() const;
    double cpuTemperature() const;
    QVariantList coreTemperatures() const;
    double cpuFrequencyMHz() const;
    double downloadKbps() const;
    double uploadKbps() const;

Q_SIGNALS:
    void updated();

private Q_SLOTS:
    void sample();

private:
    double m_cpuUsage = 0;
    double m_memoryUsage = 0;
    QString m_memoryUsed = QStringLiteral("--");
    QString m_memoryTotal = QStringLiteral("--");
    double m_diskUsage = 0;
    QString m_diskUsed = QStringLiteral("--");
    QString m_diskTotal = QStringLiteral("--");
    double m_cpuTemperature = -1;
    QVariantList m_coreTemperatures;
    double m_cpuFrequencyMHz = 0;
    double m_downloadKbps = 0;
    double m_uploadKbps = 0;

    quint64 m_previousCpuTotal = 0;
    quint64 m_previousCpuIdle = 0;
    quint64 m_previousRx = 0;
    quint64 m_previousTx = 0;
    QElapsedTimer m_elapsed;
};
