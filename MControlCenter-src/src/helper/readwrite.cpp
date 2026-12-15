/* Copyright (C) 2022  Dmitry Serov
 *
 * This file is part of MControlCenter.
 *
 * MControlCenter is free software: you can redistribute it and/or
 * modify it under the terms of the GNU General Public License as
 * published by the Free Software Foundation, either version 3 of the
 * License, or (at your option) any later version.
 *
 * MControlCenter is distributed in the hope that it will be useful,
 * but WITHOUT ANY WARRANTY; without even the implied warranty of
 * MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE. See the
 * GNU General Public License for more details.
 *
 * You should have received a copy of the GNU General Public License along
 * with MControlCenter. If not, see <https://www.gnu.org/licenses/>.
 */

#include "readwrite.h"
#include <fstream>

#include <QFile>

const QString acpi_ec_file = "/dev/ec";
const QString ec_sys_file = "/sys/kernel/debug/ec/ec0/io";
// msi-ec's debug interface works even when kernel lockdown blocks ec_sys
// write_support. It is available when msi-ec is loaded with debug=1.
const QString msi_ec_debug_dir = "/sys/devices/platform/msi-ec/debug";
QString ioFile = ec_sys_file;

ReadWrite::ReadWrite() = default;

QByteArray ReadWrite::readFromFile() const {
    if (ioFile == msi_ec_debug_dir) {
        QByteArray result(256, '\0');
        QFile file(msi_ec_debug_dir + "/ec_dump");
        if (!file.open(QIODevice::ReadOnly))
            return result;
        const QByteArray dump = file.readAll();
        for (const QByteArray &line : dump.split('\n')) {
            if (!line.startsWith("| 0x"))
                continue;
            const int firstBar = line.indexOf('|', 1); // separator after "| 0xX_"
            if (firstBar < 0)
                continue;
            bool ok = false;
            const int row = line.mid(4, 1).toInt(&ok, 16); // hex digit in "| 0xa_ |"
            if (!ok || row < 0 || row > 15)
                continue;
            // Bytes are fixed-width "xx " fields directly after "| ".
            if (line.size() < firstBar + 2 + 16 * 3)
                continue;
            for (int j = 0; j < 16; ++j)
                result[row * 16 + j] =
                        static_cast<char>(line.mid(firstBar + 2 + j * 3, 2).toInt(nullptr, 16) & 0xFF);
        }
        return result;
    }
    if (QFile file(ioFile); file.open(QIODevice::ReadOnly))
        return file.readAll();
    return {};
}

void ReadWrite::writeToFile(const int pos, BYTE value) const {
    if (ioFile == msi_ec_debug_dir) {
        QFile file(msi_ec_debug_dir + "/ec_set");
        if (file.open(QIODevice::WriteOnly | QIODevice::Truncate)) {
            const QByteArray command = QByteArray::number(pos, 16).rightJustified(2, '0') +
                                       "=" +
                                       QByteArray::number(value, 16).rightJustified(2, '0') +
                                       "\n";
            file.write(command);
        }
        return;
    }
    std::ofstream file(ioFile.toStdString(), std::ios::in | std::ios::out | std::ios::binary);
    if (file.is_open()) {
        file.seekp(pos);
        file << value;
    }
}

bool ReadWrite::isAcpiEc() const {
    if (QFile::exists(acpi_ec_file)) {
        ioFile = acpi_ec_file;
        return true;
    }
    return false;
}

bool ReadWrite::isEcSys() const {
    if (QFile::exists(msi_ec_debug_dir + "/ec_set")) {
        ioFile = msi_ec_debug_dir;
        return true;
    }
    if (QFile::exists(ec_sys_file)) {
        ioFile = ec_sys_file;
        return true;
    }
    return false;
}
