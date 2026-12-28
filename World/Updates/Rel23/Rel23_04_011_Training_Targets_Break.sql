-- The training targets of the Wandering Isle (53714, 57873) break
--
-- The Lesson of the Sandy Fist (29406) wants five of them destroyed, but they
-- could not die: a beaten target stayed at 1 health, gave the credit and reset,
-- so one target gave credit again and again. Now it dies, gives the credit of a
-- normal kill, and comes back after its respawn time of 30 seconds.
-- The five targets of entry 57873 count as 53714, but only when they die, so
-- they gave no credit at all.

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

    IF v_version = 23 AND v_structure = 4 AND v_content = 11 THEN
        SELECT '* UPDATE SKIPPED *' AS `Status`,
               '23.04.011 is already current' AS `Detail`;
        LEAVE main;
    END IF;

    IF v_version IS NULL OR v_version <> 23 OR v_structure <> 4 OR v_content <> 10 THEN
        SELECT '* UPDATE FAILED *' AS `Status`,
               'database version must be exactly 23.04.010' AS `Failed gate`;
        LEAVE main;
    END IF;

    START TRANSACTION;

    -- 0x00040000: CREATURE_FLAG_EXTRA_UNKILLABLE
    UPDATE `creature_template` SET `ExtraFlags` = `ExtraFlags` & ~0x00040000 WHERE `Entry` IN (53714, 57873);

    DELETE FROM `creature_ai_scripts` WHERE `id` = 5371402 AND `creature_id` = 53714;

    INSERT INTO `db_version`
        (`version`, `structure`, `content`, `description`, `comment`) VALUES
        (23, 4, 11, 'Training_Targets_Break',
         'The training targets of the Wandering Isle die and respawn');

    COMMIT;

    SELECT '* UPDATE COMPLETE *' AS `Status`, '23.04.011' AS `Database version`;
END main$$

DELIMITER ;

CALL `update_mangos`();
DROP PROCEDURE IF EXISTS `update_mangos`;
