-- The quests of the Wandering Isle in their order
--
-- Fifteen quests had no quest before them, so a new character was offered them
-- all over the island, up to the choice of a faction. Others opened when only one
-- of the quests that lead to them was done. The order is that of the storyline.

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

    IF v_version = 23 AND v_structure = 4 AND v_content = 19 THEN
        SELECT '* UPDATE SKIPPED *' AS `Status`,
               '23.04.019 is already current' AS `Detail`;
        LEAVE main;
    END IF;

    IF v_version IS NULL OR v_version <> 23 OR v_structure <> 4 OR v_content <> 18 THEN
        SELECT '* UPDATE FAILED *' AS `Status`,
               'database version must be exactly 23.04.018' AS `Failed gate`;
        LEAVE main;
    END IF;

    START TRANSACTION;

    -- one quest before
    UPDATE `quest_template` SET `PrevQuestId` = CASE `entry`
            WHEN 29417 THEN 29522
            WHEN 29423 THEN 29422
            WHEN 29664 THEN 29420
            WHEN 29769 THEN 29680
            WHEN 29770 THEN 29680
            WHEN 29771 THEN 29769
            WHEN 29775 THEN 29774
            WHEN 29776 THEN 29775
            WHEN 29782 THEN 29783
            WHEN 29800 THEN 29799
            WHEN 30767 THEN 29798
            WHEN 31450 THEN 29800
        END
     WHERE `entry` IN (29417, 29423, 29664, 29769, 29770, 29771, 29775, 29776, 29782, 29800, 30767, 31450);

    -- all of these before: the group leads to the next quest, which must not name one of them itself
    UPDATE `quest_template` SET `ExclusiveGroup` = -29424, `NextQuestId` = 29414 WHERE `entry` IN (29424, 29419);
    UPDATE `quest_template` SET `ExclusiveGroup` = -29418, `NextQuestId` = 29420 WHERE `entry` IN (29418, 29523);
    UPDATE `quest_template` SET `ExclusiveGroup` = -29661, `NextQuestId` = 29676 WHERE `entry` IN (29661, 29662, 29663);
    UPDATE `quest_template` SET `ExclusiveGroup` = -29666, `NextQuestId` = 29678 WHERE `entry` IN (29666, 29677);
    UPDATE `quest_template` SET `ExclusiveGroup` = -29769, `NextQuestId` = 29768 WHERE `entry` IN (29769, 29770);
    UPDATE `quest_template` SET `ExclusiveGroup` = -29768, `NextQuestId` = 29772 WHERE `entry` IN (29768, 29771);
    UPDATE `quest_template` SET `ExclusiveGroup` = -29779, `NextQuestId` = 29784 WHERE `entry` IN (29779, 29780, 29781, 29782);
    UPDATE `quest_template` SET `ExclusiveGroup` = -29788, `NextQuestId` = 29790 WHERE `entry` IN (29788, 29789);
    UPDATE `quest_template` SET `ExclusiveGroup` = -29795, `NextQuestId` = 30589 WHERE `entry` IN (29795, 30591);
    UPDATE `quest_template` SET `ExclusiveGroup` = -29793, `NextQuestId` = 29796 WHERE `entry` IN (29793, 30590);
    UPDATE `quest_template` SET `ExclusiveGroup` = -29665, `NextQuestId` = 29798 WHERE `entry` IN (29665, 29794, 29797);
    UPDATE `quest_template` SET `PrevQuestId` = 0 WHERE `entry` IN (29414, 29420, 29676, 29678, 29768, 29772, 29784, 29790, 30589, 29796, 29798);

    INSERT INTO `db_version`
        (`version`, `structure`, `content`, `description`, `comment`) VALUES
        (23, 4, 19, 'Wandering_Isle_Quest_Order',
         'Quests of the Wandering Isle need the quests before them');

    COMMIT;

    SELECT '* UPDATE COMPLETE *' AS `Status`, '23.04.019' AS `Database version`;
END main$$

DELIMITER ;

CALL `update_mangos`();
DROP PROCEDURE IF EXISTS `update_mangos`;
