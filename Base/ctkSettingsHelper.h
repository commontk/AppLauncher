#ifndef __ctkSettingsHelper_h
#define __ctkSettingsHelper_h

// Qt includes
#include <QHash>
#include <QString>
#include <QStringList>

#include "CTKAppLauncherLibExport.h"

class QSettings;

namespace ctk
{

/// Read list of value stored in an array into a QStringList
CTK_APPLAUNCHER_LIB_EXPORT QStringList readArrayValues(QSettings& settings, const QString& arrayName, const QString fieldName);

/// Read list of value stored in a group into a QHash<QString, QString>
CTK_APPLAUNCHER_LIB_EXPORT QHash<QString, QString> readKeyValuePairs(QSettings& settings, const QString& groupName);

/// Write QStringList
CTK_APPLAUNCHER_LIB_EXPORT void writeArrayValues(QSettings& settings, const QStringList& values, const QString& arrayName, const QString fieldName);

/// Write QHash<QString, QString>
CTK_APPLAUNCHER_LIB_EXPORT void writeKeyValuePairs(QSettings& settings, const QHash<QString, QString>& map, const QString& groupName);

} // namespace ctk

#endif
