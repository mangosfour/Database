-- The Cave of Meditation (quest 29414), and names for objects of the Wandering Isle
--
-- Master Shang Xi comes to the mouth of the cave when the meditation is over, and leaves
-- with quest 29522. He stood there as soon as the quest was taken. He gets a marker of his
-- own (invisibility 8). The progress bar is shown only while the quest is not complete.
--
-- The scroll above Aysa (209364) casts a summon of Master Li Fei that has no place to put
-- him, so a click ended in "Interrupted". The scene brings him by itself: the scroll is
-- scenery and can no longer be clicked. The names describe the models of objects that
-- showed "unk name" to the player.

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

    IF v_version = 23 AND v_structure = 4 AND v_content = 26 THEN
        SELECT '* UPDATE SKIPPED *' AS `Status`,
               '23.04.026 is already current' AS `Detail`;
        LEAVE main;
    END IF;

    IF v_version IS NULL OR v_version <> 23 OR v_structure <> 4 OR v_content <> 25 THEN
        SELECT '* UPDATE FAILED *' AS `Status`,
               'database version must be exactly 23.04.025' AS `Failed gate`;
        LEAVE main;
    END IF;

    START TRANSACTION;

    UPDATE `creature_addon` SET `auras` = '126160 49415' WHERE `guid` = 8500722;

    DELETE FROM `conditions` WHERE `condition_entry` BETWEEN 57888 AND 57893;
    INSERT INTO `conditions` (`condition_entry`, `type`, `value1`, `value2`, `comments`) VALUES
        (57888, 9, 29414, 2, 'Quest 29414 complete, not handed in'),
        (57889, -2, 57883, 57888, 'Quest 29414 complete or rewarded'),
        (57890, 8, 29522, 0, 'Quest 29522 rewarded'),
        (57891, -3, 57890, 0, 'Quest 29522 not rewarded'),
        (57892, -1, 57889, 57891, 'Quest 29414 complete, 29522 not rewarded: Master Shang Xi is at the cave'),
        (57893, 9, 29414, 1, 'Quest 29414 taken, not complete');

    DELETE FROM `spell_area` WHERE (`spell` = 49417 AND `area` = 5736) OR (`spell` = 116421 AND `area` = 5848);
    INSERT INTO `spell_area`
        (`spell`, `area`, `quest_start`, `quest_start_active`, `quest_end`, `condition_id`,
         `aura_spell`, `racemask`, `gender`, `autocast`) VALUES
        (49417, 5736, 0, 0, 0, 57892, 0, 0, 2, 1),
        (116421, 5848, 0, 0, 0, 57893, 0, 0, 2, 1);

    UPDATE `gameobject_template` SET `flags` = `flags` | 16 WHERE `entry` = 209364;

    UPDATE `gameobject_template` SET `name` = 'Scroll' WHERE `entry` = 209364 AND `name` = 'unk name';
    UPDATE `gameobject_template` SET `name` = 'Gong' WHERE `entry` = 209626 AND `name` = 'unk name';
    UPDATE `gameobject_template` SET `name` = 'Brazier' WHERE `entry` = 209924 AND `name` = 'unk name';
    UPDATE `gameobject_template` SET `name` = 'Campfire' WHERE `entry` IN (209754, 209983) AND `name` = 'unk name';
    UPDATE `gameobject_template` SET `name` = 'Wood Carving' WHERE `entry` = 214354 AND `name` = 'unk name';

    INSERT INTO `db_version`
        (`version`, `structure`, `content`, `description`, `comment`) VALUES
        (23, 4, 26, 'Cave_Of_Meditation',
         'Shang Xi, progress bar and scroll of quest 29414; object names');

    COMMIT;

    SELECT '* UPDATE COMPLETE *' AS `Status`, '23.04.026' AS `Database version`;
END main$$

DELIMITER ;

CALL `update_mangos`();
DROP PROCEDURE IF EXISTS `update_mangos`;
