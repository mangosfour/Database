-- spell_proc_event is keyed by the first rank of a spell. In 5.x Seal of Truth
-- (31801) replaces Seal of Command (105361), so the row belongs to that one.
-- Needs the server that orders the ranks by the level at which they are learned.
--
-- spell_proc_event is MyISAM: both statements can be repeated.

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

    IF v_version = 23 AND v_structure = 4 AND v_content = 3 THEN
        SELECT '* UPDATE SKIPPED *' AS `Status`,
               '23.04.003 is already current' AS `Detail`;
        LEAVE main;
    END IF;

    IF v_version IS NULL OR v_version <> 23 OR v_structure <> 4 OR v_content <> 2 THEN
        SELECT '* UPDATE FAILED *' AS `Status`,
               'database version must be exactly 23.04.002' AS `Failed gate`;
        LEAVE main;
    END IF;

    START TRANSACTION;

    REPLACE INTO `spell_proc_event` (`entry`, `SchoolMask`) VALUES (105361, 1);
    DELETE FROM `spell_proc_event` WHERE `entry` = 31801;


    INSERT INTO `db_version`
        (`version`, `structure`, `content`, `description`, `comment`) VALUES
        (23, 4, 3, 'Seal of Truth Proc',
         'Move the proc row of Seal of Truth to its first rank');

    COMMIT;

    SELECT '* UPDATE COMPLETE *' AS `Status`, '23.04.003' AS `Database version`;
END main$$

DELIMITER ;

CALL `update_mangos`();
DROP PROCEDURE IF EXISTS `update_mangos`;
