-- The Lesson of the Sandy Fist (29406) follows the first class quest
--
-- Master Shang Xi offered it to every new pandaren beside Much to Learn. It is
-- the third quest of the story: each class version of The Lesson of the Iron
-- Bough now opens it (NextQuestId: any one of them is enough).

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

    IF v_version = 23 AND v_structure = 4 AND v_content = 10 THEN
        SELECT '* UPDATE SKIPPED *' AS `Status`,
               '23.04.010 is already current' AS `Detail`;
        LEAVE main;
    END IF;

    IF v_version IS NULL OR v_version <> 23 OR v_structure <> 4 OR v_content <> 9 THEN
        SELECT '* UPDATE FAILED *' AS `Status`,
               'database version must be exactly 23.04.009' AS `Failed gate`;
        LEAVE main;
    END IF;

    START TRANSACTION;

    UPDATE `quest_template` SET `NextQuestId` = 29406
     WHERE `entry` IN (30027, 30033, 30034, 30035, 30036, 30037, 30038);

    INSERT INTO `db_version`
        (`version`, `structure`, `content`, `description`, `comment`) VALUES
        (23, 4, 10, 'Lesson_of_the_Sandy_Fist',
         'The Lesson of the Sandy Fist needs the first class quest');

    COMMIT;

    SELECT '* UPDATE COMPLETE *' AS `Status`, '23.04.010' AS `Database version`;
END main$$

DELIMITER ;

CALL `update_mangos`();
DROP PROCEDURE IF EXISTS `update_mangos`;
