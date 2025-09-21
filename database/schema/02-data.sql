-- Initial data for TFS 1.2 Tibia 8.0 Server
USE `tibia`;

-- Insert groups
INSERT INTO `groups` (`id`, `name`, `flags`, `access`, `maxdepotitems`, `maxvipentries`) VALUES
(1, 'Player', 0, 0, 2000, 100),
(2, 'Tutor', 16777216, 1, 2000, 100),
(3, 'Senior Tutor', 68719738880, 2, 2000, 100),
(4, 'Gamemaster', 137438953471, 3, 2000, 100),
(5, 'Community Manager', 137959915520, 4, 2000, 100),
(6, 'God', 268435455, 5, 2000, 100);

-- Create admin account
INSERT INTO `accounts` (`name`, `password`, `type`, `premdays`, `email`, `creation`) VALUES
('god', SHA1('god'), 5, 65535, 'admin@tibia.com', UNIX_TIMESTAMP());

-- Create God character
INSERT INTO `players` (`name`, `group_id`, `account_id`, `level`, `vocation`, `health`, `healthmax`, `experience`, `looktype`, `town_id`, `posx`, `posy`, `posz`, `cap`, `sex`) VALUES
('God Admin', 6, 1, 100, 0, 1000, 1000, 4200000, 75, 1, 1000, 1000, 7, 1000, 1);

-- Sample player account
INSERT INTO `accounts` (`name`, `password`, `type`, `premdays`, `email`, `creation`) VALUES
('sample', SHA1('sample'), 1, 30, 'player@tibia.com', UNIX_TIMESTAMP());

-- Sample characters for different vocations
INSERT INTO `players` (`name`, `group_id`, `account_id`, `level`, `vocation`, `health`, `healthmax`, `experience`, `looktype`, `town_id`, `posx`, `posy`, `posz`, `cap`, `sex`, `skill_fist`, `skill_club`, `skill_sword`, `skill_axe`, `skill_dist`, `skill_shielding`, `skill_fishing`) VALUES
('Rook Sample', 1, 2, 8, 0, 185, 185, 4200, 130, 1, 1000, 1000, 7, 400, 1, 20, 20, 20, 20, 20, 20, 20),
('Sorcerer Sample', 1, 2, 20, 1, 185, 1000, 24500, 130, 2, 100, 100, 7, 470, 1, 15, 15, 15, 15, 15, 15, 15),
('Druid Sample', 1, 2, 20, 2, 185, 1000, 24500, 130, 2, 100, 100, 7, 470, 2, 15, 15, 15, 15, 15, 15, 15),
('Paladin Sample', 1, 2, 20, 3, 245, 245, 24500, 129, 2, 100, 100, 7, 530, 1, 15, 15, 15, 15, 30, 25, 15),
('Knight Sample', 1, 2, 20, 4, 345, 345, 24500, 131, 2, 100, 100, 7, 630, 1, 25, 25, 30, 25, 15, 30, 15);

-- Server configuration
INSERT INTO `server_config` (`config`, `value`) VALUES
('db_version', '38'),
('motd_hash', ''),
('motd_num', '0'),
('players_record', '0');

-- Sample guild
INSERT INTO `guilds` (`id`, `name`, `ownerid`, `creationdata`, `checkdata`, `motd`) VALUES
(1, 'Sample Guild', 3, UNIX_TIMESTAMP(), UNIX_TIMESTAMP(), 'Welcome to our guild!');

-- Guild ranks
INSERT INTO `guild_ranks` (`id`, `guild_id`, `name`, `level`) VALUES
(1, 1, 'Leader', 3),
(2, 1, 'Vice-Leader', 2),
(3, 1, 'Member', 1);

-- Guild membership
INSERT INTO `guild_membership` (`player_id`, `guild_id`, `rank_id`, `nick`) VALUES
(3, 1, 1, 'Guild Master');