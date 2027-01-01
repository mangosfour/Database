-- The plaque "Liu Lang, The First Explorer" (214353) in the Temple of Five Dawns can be read
--
-- It opens page 4601, which was missing. The text is from Warcraft Wiki. Object 214354 in the
-- Wood of Staves is called "Liu Lang's Final Rest"; its page 4602 is still missing.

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

    IF v_version = 23 AND v_structure = 4 AND v_content = 32 THEN
        SELECT '* UPDATE SKIPPED *' AS `Status`,
               '23.04.032 is already current' AS `Detail`;
        LEAVE main;
    END IF;

    IF v_version IS NULL OR v_version <> 23 OR v_structure <> 4 OR v_content <> 31 THEN
        SELECT '* UPDATE FAILED *' AS `Status`,
               'database version must be exactly 23.04.031' AS `Failed gate`;
        LEAVE main;
    END IF;

    START TRANSACTION;

    DELETE FROM `page_text` WHERE `entry` = 4601;
    INSERT INTO `page_text` (`entry`, `text`, `next_page`) VALUES
        (4601, '"Every horizon is a treasure chest; Every blank map a story waiting to be told."$B-Liu Lang$B$BThe first pandaren explorer, Liu Lang disembarked from the mainland on the back of the great turtle Shen-zin Su. His discoveries proved that the rest of the world had survived the Sundering.$B$BHe would return to Pandaria every five years, gathering more wanderers and explorers with each visit, until his death at the age of 122. The turtle Shen-zin Su has not returned to Pandaria since.', 0);

    UPDATE `gameobject_template` SET `name` = 'Liu Lang''s Final Rest' WHERE `entry` = 214354;

    INSERT INTO `db_version`
        (`version`, `structure`, `content`, `description`, `comment`) VALUES
        (23, 4, 32, 'Liu_Lang_Plaque',
         'The plaque of Liu Lang in the Temple of Five Dawns can be read');

    COMMIT;

    SELECT '* UPDATE COMPLETE *' AS `Status`, '23.04.032' AS `Database version`;
END main$$

DELIMITER ;

CALL `update_mangos`();
DROP PROCEDURE IF EXISTS `update_mangos`;
