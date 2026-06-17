#!/bin/sh

# if [ ! -f "/etc/vsftpd/vsftpd.conf.bak" ]; then
    # mkdir -p /var/www/html

    # Backup config
    # cp /etc/vsftpd/vsftpd.conf /etc/vsftpd/vsftpd.conf.bak

    # Create FTP user (Alpine style)
    adduser -D $FTP_USER
    echo "$FTP_USER:$FTP_PASS" | chpasswd

    # Set permissions
    # chown -R $FTP_USER:$FTP_USER /var/www/html

    # Add user to vsftpd list
    echo $FTP_USER | tee -a /etc/vsftpd.userlist > /dev/null
    mkdir -p /home/$FTP_USER/ftp
    mkdir -p /home/$FTP_USER/ftp/files
    chown -R nobody:nogroup /home/$FTP_USER/ftp
    chmod a-w /home/$FTP_USER/ftp
    chown -R $FTP_USER:$FTP_USER /home/$FTP_USER/ftp/files

# fi

echo "FTP started on :21..."
exec /usr/sbin/vsftpd -obackground=NO /etc/vsftpd/vsftpd.conf

