<?php
// Gesior ACC 2019 Configuration for Docker Environment

$config['server'] = array();
$config['server']['sqlType'] = 'mysql';
$config['server']['sqlHost'] = 'mysql';  // Docker service name
$config['server']['sqlPort'] = 3306;
$config['server']['sqlUser'] = 'tibia';
$config['server']['sqlPass'] = 'tibia123';
$config['server']['sqlDatabase'] = 'tibia';

$config['site'] = array();
$config['site']['serverPath'] = '/home/tibia/server/';
$config['site']['useServerConfigCache'] = false;
$config['site']['server_name'] = 'Tibia 8.0 Server';
$config['site']['timezone'] = 'Europe/Stockholm';

// Shop & features
$config['site']['shop_system'] = true;
$config['site']['download_page'] = true;
$config['site']['serverinfo_page'] = true;
$config['site']['guildwar_enabled'] = true;
$config['site']['guild_need_level'] = 20;
$config['site']['guild_need_pacc'] = false;

// Admin settings
$config['site']['access_admin_panel'] = 6;
$config['site']['send_emails'] = true;
$config['site']['mail_address'] = 'admin@tibia.com';

// SMTP Settings (optional)
$config['site']['smtp_enabled'] = false;
$config['site']['smtp_host'] = '';
$config['site']['smtp_port'] = 25;
$config['site']['smtp_auth'] = false;
$config['site']['smtp_user'] = '';
$config['site']['smtp_pass'] = '';

// Layout settings
$config['site']['layout'] = 'tibiacom';
$config['site']['vdarkborder'] = '#505050';
$config['site']['darkborder'] = '#D4C0A1';
$config['site']['lightborder'] = '#F1E0C6';

// Client download
$config['site']['client'] = array();
$config['site']['client']['download_url'] = 'http://www.tibia.com/download/';
$config['site']['client']['version'] = 800;
$config['site']['client']['protocol'] = '8.0';

// Account manager settings
$config['site']['create_account_verify_mail'] = false;
$config['site']['verify_code'] = false;
$config['site']['newaccount_premdays'] = 0;
$config['site']['one_email'] = false;

// Character settings
$config['site']['newchar_vocations'] = array(0, 1, 2, 3, 4);  // Allow all vocations including rookies
$config['site']['newchar_towns'] = array(1, 2, 3, 4, 5);  // Available starting towns
$config['site']['max_players_per_account'] = 7;

// House system
$config['site']['house_system'] = true;
$config['site']['house_level'] = 1;

// Highscores
$config['site']['show_vocation_in_highscores'] = true;
$config['site']['groups_hidden'] = array(6, 5, 4);  // Hide admin groups from highscores

// Rates display
$config['site']['exp_stages'] = false;
$config['site']['exp_rate'] = 5;
$config['site']['skill_rate'] = 3;
$config['site']['magic_rate'] = 3;
$config['site']['loot_rate'] = 2;

// Security
$config['site']['password_type'] = 'sha1';

// Gesior ACC features
$config['site']['download'] = true;
$config['site']['gallery'] = true;
$config['site']['bugtracker'] = false;
$config['site']['forum'] = false;
?>