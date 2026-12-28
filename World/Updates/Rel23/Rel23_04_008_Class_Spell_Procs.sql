-- Which spells set off or use up five class effects.
--
-- The server read the spell family from the wrong column of SpellClassOptions.dbc, so rows of
-- spell_proc_event with a family never matched a class spell. With the right column they do, and these five
-- name no spell or one of an older client. The flags are those of the 5.4.8 client.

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

    IF v_version = 23 AND v_structure = 4 AND v_content = 8 THEN
        SELECT '* UPDATE SKIPPED *' AS `Status`,
               '23.04.008 is already current' AS `Detail`;
        LEAVE main;
    END IF;

    IF v_version IS NULL OR v_version <> 23 OR v_structure <> 4 OR v_content <> 7 THEN
        SELECT '* UPDATE FAILED *' AS `Status`,
               'database version must be exactly 23.04.007' AS `Failed gate`;
        LEAVE main;
    END IF;

    START TRANSACTION;

    -- Improved Counterspell: only Counterspell. Set off by every arcane spell, it silenced the mage.
    UPDATE `spell_proc_event` SET `SpellFamilyMaskA0` = 0x4000 WHERE `entry` = 12598 AND `SpellFamilyName` = 3;

    -- Find Weakness: only Ambush, Garrote and Cheap Shot
    UPDATE `spell_proc_event` SET `SpellFamilyMaskA0` = 0x100 | 0x200 | 0x400 WHERE `entry` = 91023 AND `SpellFamilyName` = 8;

    -- Momentum: once for each Roll or Chi Torpedo; both do no damage, so it goes by the end of the cast
    UPDATE `spell_proc_event`
    SET `SpellFamilyMaskA1` = 0, `SpellFamilyMaskB1` = 0, `SpellFamilyMaskC1` = 0,
        `SpellFamilyMaskB0` = 0x40000 | 0x2, `procEx` = 0x80000
    WHERE `entry` = 115174 AND `SpellFamilyName` = 53;

    -- Bloodsurge: used up by Wild Strike
    UPDATE `spell_proc_event`
    SET `SpellFamilyMaskB0` = 0, `SpellFamilyMaskB1` = 0, `SpellFamilyMaskB2` = 0,
        `SpellFamilyMaskC0` = 0x20, `SpellFamilyMaskC1` = 0x20, `procFlags` = 0x10, `procEx` = 0
    WHERE `entry` = 46916 AND `SpellFamilyName` = 4;

    -- Glyph of Rude Interruption: an interrupt with Pummel, not a hit with Hamstring
    UPDATE `spell_proc_event`
    SET `SpellFamilyMaskA0` = 0x8, `SpellFamilyMaskA1` = 0, `SpellFamilyMaskA2` = 0, `procEx` = 0x1000
    WHERE `entry` = 58372 AND `SpellFamilyName` = 4;

    INSERT INTO `db_version`
        (`version`, `structure`, `content`, `description`, `comment`) VALUES
        (23, 4, 8, 'Class_Spell_Procs',
         'Improved Counterspell, Find Weakness and others');

    COMMIT;

    SELECT '* UPDATE COMPLETE *' AS `Status`, '23.04.008' AS `Database version`;
END main$$

DELIMITER ;

CALL `update_mangos`();
DROP PROCEDURE IF EXISTS `update_mangos`;
