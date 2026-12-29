#!/bin/bash

#=================================================
# COMMON VARIABLES AND CUSTOM HELPERS
#=================================================

# Path for the service to retrieve the Calibre tools
path_with_calibre="$install_dir/tools/calibre:$install_dir/bin:$data_dir/bin:$PATH"

log_file=/var/log/$app/$app.log
access_log_file=/var/log/$app/$app-access.log



debian_maj_version=$(sed 's/\..*//' /etc/debian_version)

if [ "$debian_maj_version" -eq 12 ] ; then
    pypath="python3.11"
elif [ "$debian_maj_version" -eq 13 ] ; then
    pypath="python3.13"
elif [ "$debian_maj_version" -eq 14 ] ; then
    pypath="python3.15"
fi

_ynh_adapt_cwa_db() {

  # Correct path of binaries
  sqlite3 $install_dir/config/app.db "UPDATE settings SET config_kepubifypath='$install_dir/tools/kepubify'"
  sqlite3 $install_dir/config/app.db "UPDATE settings SET config_binariesdir='$install_dir/tools/calibre'"
  sqlite3 $install_dir/config/app.db "UPDATE settings SET config_converterpath='$install_dir/tools/calibre/ebook-convert'"

  # Add correct ldap values for ldap support
  sqlite3 $install_dir/config/app.db "UPDATE settings SET config_login_type='1'"
  sqlite3 $install_dir/config/app.db "UPDATE settings SET config_ldap_provider_url='localhost'"
  sqlite3 $install_dir/config/app.db "UPDATE settings SET config_ldap_dn='dc=yunohost,dc=org'"
  sqlite3 $install_dir/config/app.db "UPDATE settings SET config_ldap_user_object='(&(objectClass=posixAccount)(permission=cn=$app.main,ou=permission,dc=yunohost,dc=org)(uid=%s))'"
  sqlite3 $install_dir/config/app.db "UPDATE settings SET config_ldap_group_object_filter='(&(objectClass=posixGroup)(cn=%s.main))'"

  sqlite3 $install_dir/config/app.db "UPDATE settings SET config_reverse_proxy_login_header_name='X-Remote-User', config_allow_reverse_proxy_header_login='True', config_allow_reverse_proxy_header_login=1 WHERE ID=1;"

  # Correct logs path
  sqlite3 $install_dir/config/app.db "UPDATE settings SET config_logfile='$log_file'"
  sqlite3 $install_dir/config/app.db "UPDATE settings SET config_access_log='1'"
  sqlite3 $install_dir/config/app.db "UPDATE settings SET config_access_logfile='$access_log_file'"

  # Correct mail settings
  sqlite3 $install_dir/config/app.db "UPDATE settings SET mail_server='$domain'"
  sqlite3 $install_dir/config/app.db "UPDATE settings SET mail_port='587'"
  sqlite3 $install_dir/config/app.db "UPDATE settings SET mail_use_ssl='1'"
  sqlite3 $install_dir/config/app.db "UPDATE settings SET mail_login='$app'"
  sqlite3 $install_dir/config/app.db "UPDATE settings SET mail_password='$mail_pwd'"
  sqlite3 $install_dir/config/app.db "UPDATE settings SET mail_from='$app@$domain'"

  # Correct misc
  sqlite3 $install_dir/config/app.db "UPDATE settings SET config_external_port='$port'"
}
