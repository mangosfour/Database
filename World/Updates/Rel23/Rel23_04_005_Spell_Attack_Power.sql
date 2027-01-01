-- Shares of the attack power for class spells, from the tooltips of the 5.4.8 client.
-- The server takes the shares of the spell power from SpellEffect.dbc, and works out
-- the finishing moves of rogues and druids itself.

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

    IF v_version = 23 AND v_structure = 4 AND v_content = 5 THEN
        SELECT '* UPDATE SKIPPED *' AS `Status`,
               '23.04.005 is already current' AS `Detail`;
        LEAVE main;
    END IF;

    IF v_version IS NULL OR v_version <> 23 OR v_structure <> 4 OR v_content <> 4 THEN
        SELECT '* UPDATE FAILED *' AS `Status`,
               'database version must be exactly 23.04.004' AS `Failed gate`;
        LEAVE main;
    END IF;

    START TRANSACTION;

    -- Shares of the attack power, as the tooltips of the client state them.
    DELETE FROM `spell_bonus_data` WHERE `entry` IN (
        703, 1079, 1943, 2098, 13797, 22568, 31804, 32645, 33745,
        45477, 45524, 47632, 47633, 49184, 53301, 77758, 106830, 117952,
        122283, 124081, 124098, 124101, 125033, 130654, 132463, 132467, 148135);
    INSERT INTO `spell_bonus_data`
        (`entry`, `direct_bonus`, `dot_bonus`, `ap_bonus`, `ap_dot_bonus`, `comments`) VALUES
        (703, 0, 0, 0, 0.078, 'Rogue - Garrote'),
        (13797, 0, 0, 0, 0.02, 'Hunter - Immolation Trap'),
        (31804, 0, 0, 0.142, 0, 'Paladin - Judgment of Truth'),
        (33745, 0, 0, 0.616, 0.0512, 'Druid - Lacerate'),
        (45477, 0, 0, 0.319, 0, 'Death Knight - Icy Touch'),
        (45524, 0, 0, 0.08, 0, 'Death Knight - Chains of Ice'),
        (47632, 0, 0, 0.514, 0, 'Death Knight - Death Coil'),
        (47633, 0, 0, 1.799, 0, 'Death Knight - Death Coil'),
        (49184, 0, 0, 0.738, 0, 'Death Knight - Howling Blast'),
        (53301, 0, 0, 0.391, 0.391, 'Hunter - Explosive Shot'),
        (77758, 0, 0, 0.191, 0.141, 'Druid - Thrash'),
        (106830, 0, 0, 0.191, 0.141, 'Druid - Thrash'),
        (117952, 0, 0, 0, 0.386, 'Monk - Crackling Jade Lightning'),
        (122283, 0, 0, 0.495, 0, 'Death Knight - Death Coil'),
        (124081, 0, 0, 0, 0.09, 'Monk - Zen Sphere'),
        (124098, 0, 0, 0.09, 0, 'Monk - Zen Sphere'),
        (124101, 0, 0, 0.234, 0, 'Monk - Zen Sphere: Detonate'),
        (125033, 0, 0, 0.368, 0, 'Monk - Zen Sphere: Detonate'),
        (130654, 0, 0, 1, 0, 'Monk - Chi Burst'),
        (132463, 0, 0, 0.45, 0, 'Monk - Chi Wave'),
        (132467, 0, 0, 0.45, 0, 'Monk - Chi Wave'),
        (148135, 0, 0, 1.21, 0, 'Monk - Chi Burst');

    INSERT INTO `db_version`
        (`version`, `structure`, `content`, `description`, `comment`) VALUES
        (23, 4, 5, 'Spell Attack Power',
         'Attack power shares of class spells from the 5.4.8 tooltips');

    COMMIT;

    SELECT '* UPDATE COMPLETE *' AS `Status`, '23.04.005' AS `Database version`;
END main$$

DELIMITER ;

CALL `update_mangos`();
DROP PROCEDURE IF EXISTS `update_mangos`;
