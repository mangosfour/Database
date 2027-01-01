-- Aysa leaves the pier when she goes to the cave
--
-- On accepting quest 29414 a copy of Aysa runs to the Cave of Meditation, but the Aysa
-- on the pier stayed until the quest was handed in. She is now there only while the quest
-- is neither taken nor rewarded. The script npc_aysa_tushui removes the marker at once.

DROP PROCEDURE IF EXISTS `update_mangos`;

DELIMITER $$

CREATE PROCEDURE `update_mangos`()
main: BEGIN
    DECLARE v_version INT DEFAULT NULL;
    DECLARE v_structure INT DEFAULT NULL;
    DECLARE v_content INT DEFAULT NULL;
    DECLARE v_sql_message TEXT DEFAULT NULL;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        GET DIAGNOSTICS CONDITION 1 v_sql_message = MESSAGE_TEXT;
        ROLLBACK;
        SELECT '* UPDATE FAILED *' AS `Status`, v_sql_message AS `SQL error`;
    END;

    SELECT `version`, `structure`, `content`
      INTO v_version, v_structure, v_content
      FROM `db_version`
     ORDER BY `version` DESC, `structure` DESC, `content` DESC
     LIMIT 1;

    IF v_version = 23 AND v_structure = 4 AND v_content = 24 THEN
        SELECT '* UPDATE SKIPPED *' AS `Status`,
               '23.04.024 is already current' AS `Detail`;
        LEAVE main;
    END IF;

    IF v_version IS NULL OR v_version <> 23 OR v_structure <> 4 OR v_content <> 23 THEN
        SELECT '* UPDATE FAILED *' AS `Status`,
               'database version must be exactly 23.04.023' AS `Failed gate`;
        LEAVE main;
    END IF;

    START TRANSACTION;

    DELETE FROM `conditions` WHERE `condition_entry` BETWEEN 57884 AND 57887;
    INSERT INTO `conditions` (`condition_entry`, `type`, `value1`, `value2`, `comments`) VALUES
        (57884, 9, 29414, 0, 'Quest 29414 taken'),
        (57885, -2, 57883, 57884, 'Quest 29414 taken or rewarded'),
        (57886, -3, 57885, 0, 'Quest 29414 neither taken nor rewarded'),
        (57887, -1, 57877, 57886, 'Quest 29419 complete, 29414 not taken: Aysa is on the pier');

    UPDATE `spell_area` SET `condition_id` = 57887 WHERE `spell` = 90161 AND `area` = 5736;

    INSERT INTO `db_version`
        (`version`, `structure`, `content`, `description`, `comment`) VALUES
        (23, 4, 24, 'Aysa_Leaves_The_Pier',
         'Aysa is no longer on the pier while quest 29414 is taken');

    COMMIT;

    SELECT '* UPDATE COMPLETE *' AS `Status`, '23.04.024' AS `Database version`;
END main$$

DELIMITER ;

CALL `update_mangos`();
DROP PROCEDURE IF EXISTS `update_mangos`;
