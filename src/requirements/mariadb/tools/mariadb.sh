#!/bin/sh
set -e

mkdir -p /run/mysqld
chown -R mysql:mysql /run/mysqld

if [ ! -d "/var/lib/mysql/mysql" ]; then
    echo "Initializing MariaDB data directory..."
    mysql_install_db --user=mysql --datadir=/var/lib/mysql

    mysqld --user=mysql --bootstrap << EOF
FLUSH PRIVILEGES;
ALTER USER 'root'@'localhost' IDENTIFIED BY '$SQL_ROOT_PASSWORD';

CREATE DATABASE IF NOT EXISTS $SQL_DATABASE;
CREATE USER '$SQL_USER'@'%' IDENTIFIED BY '$SQL_PASSWORD';

GRANT ALL PRIVILEGES ON $SQL_DATABASE.* TO '$SQL_USER'@'%';

DELETE FROM mysql.user WHERE User='';
DROP DATABASE IF EXISTS test;   
DELETE FROM mysql.db WHERE Db='test' OR Db='test\\_%';
FLUSH PRIVILEGES;
EOF
fi

echo "Starting MariaDB server..."

exec mariadbd --user=mysql --datadir=/var/lib/mysql
