-- The people of the Wandering Isle move on with the story
--
-- Almost every copy of Aysa, Ji, Master Shang Xi, Jojo, Liang, the spirits and
-- the others stood in its place from the start. Now each copy is there for its
-- own part of the story. Most of them get a quest invisibility (creature_addon),
-- and the player the spell that sees it while the quests are right (spell_area).
-- The quests at both ends of a part are taken and handed in within it.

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

    IF v_version = 23 AND v_structure = 4 AND v_content = 20 THEN
        SELECT '* UPDATE SKIPPED *' AS `Status`,
               '23.04.020 is already current' AS `Detail`;
        LEAVE main;
    END IF;

    IF v_version IS NULL OR v_version <> 23 OR v_structure <> 4 OR v_content <> 19 THEN
        SELECT '* UPDATE FAILED *' AS `Status`,
               'database version must be exactly 23.04.019' AS `Failed gate`;
        LEAVE main;
    END IF;

    START TRANSACTION;

    -- a second Huo inside the first one, and three who stand where the scene of the Mandori gate puts its own
    DELETE FROM `creature_addon` WHERE `guid` IN (8500928, 8502129, 8502130, 8502131);
    DELETE FROM `creature` WHERE `guid` IN (8500928, 8502129, 8502130, 8502131) AND `map` = 860;

    DELETE FROM `conditions` WHERE `condition_entry` BETWEEN 57829 AND 57874;
    INSERT INTO `conditions` (`condition_entry`, `type`, `value1`, `value2`, `comments`) VALUES
        (57829, 8, 29418, 0, 'Quest 29418 rewarded'),
        (57830, 8, 29523, 0, 'Quest 29523 rewarded'),
        (57831, -1, 57829, 57830, 'Quests 29418 and 29523 rewarded'),
        (57832, 8, 29420, 0, 'Quest 29420 rewarded'),
        (57833, -3, 57832, 0, 'Quest 29420 not rewarded'),
        (57834, -1, 57831, 57833, 'Quest 29420 open: Master Shang Xi is beside Ji'),
        (57835, 9, 29678, 0, 'Quest 29678 taken'),
        (57836, 8, 29678, 0, 'Quest 29678 rewarded'),
        (57837, -2, 57835, 57836, 'Quest 29678 taken or rewarded'),
        (57838, 9, 29680, 0, 'Quest 29680 taken'),
        (57839, 8, 29680, 0, 'Quest 29680 rewarded'),
        (57840, -2, 57838, 57839, 'Quest 29680 taken or rewarded'),
        (57841, -3, 57840, 0, 'Quest 29680 neither taken nor rewarded'),
        (57842, -1, 57837, 57841, 'From quest 29678 until 29680 is taken: Aysa, Liang and Shu are at the pool'),
        (57843, 9, 30767, 0, 'Quest 30767 taken'),
        (57844, 8, 30767, 0, 'Quest 30767 rewarded'),
        (57845, -2, 57843, 57844, 'Quest 30767 taken or rewarded'),
        (57846, 9, 29799, 0, 'Quest 29799 taken'),
        (57847, 8, 29799, 0, 'Quest 29799 rewarded'),
        (57848, -2, 57846, 57847, 'Quest 29799 taken or rewarded'),
        (57849, -3, 57848, 0, 'Quest 29799 neither taken nor rewarded'),
        (57850, -1, 57845, 57849, 'From quest 30767 until 29799 is taken: Ji is above the wound'),
        (57851, 8, 29410, 0, 'Quest 29410 rewarded'),
        (57852, -3, 57851, 0, 'Quest 29410 not rewarded'),
        (57853, -1, 57825, 57852, 'Quest 29409 complete, 29410 not rewarded: Master Shang Xi is at the bridge'),
        (57854, 8, 29786, 0, 'Quest 29786 rewarded'),
        (57855, 9, 29786, 0, 'Quest 29786 taken'),
        (57856, 9, 29786, 1, 'Quest 29786 taken, not complete'),
        (57857, -3, 57856, 0, 'Quest 29786 not taken or complete'),
        (57858, -1, 57855, 57857, 'Quest 29786 complete, not handed in'),
        (57859, -2, 57854, 57858, 'Quest 29786 complete or rewarded'),
        (57860, 8, 29787, 0, 'Quest 29787 rewarded'),
        (57861, -3, 57860, 0, 'Quest 29787 not rewarded'),
        (57862, -1, 57859, 57861, 'Quest 29786 complete, 29787 not rewarded: Zhao-Ren is dead'),
        (57863, 8, 29423, 0, 'Quest 29423 rewarded'),
        (57864, 9, 29775, 0, 'Quest 29775 taken'),
        (57865, 8, 29775, 0, 'Quest 29775 rewarded'),
        (57866, -2, 57864, 57865, 'Quest 29775 taken or rewarded'),
        (57867, 9, 29791, 0, 'Quest 29791 taken'),
        (57868, 8, 29791, 0, 'Quest 29791 rewarded'),
        (57869, -2, 57867, 57868, 'Quest 29791 taken or rewarded'),
        (57870, 9, 29800, 0, 'Quest 29800 taken'),
        (57871, 8, 29800, 0, 'Quest 29800 rewarded'),
        (57872, -2, 57870, 57871, 'Quest 29800 taken or rewarded'),
        (57873, 9, 29421, 1, 'Quest 29421 taken, not complete'),
        (57874, -3, 57873, 0, 'Quest 29421 not taken or complete');

    -- what the player sees, and when
    DELETE FROM `spell_area` WHERE `area` IN (5736, 5825, 5829, 5835, 5846) AND `spell` IN (102393, 102395, 102398, 95477, 94567, 90161, 92033, 102367, 100676, 84481, 105362, 102614, 102615, 81742, 98392, 98433, 94680, 98564, 98920, 103339, 60922, 103458, 100044, 92835);
    INSERT INTO `spell_area`
        (`spell`, `area`, `quest_start`, `quest_start_active`, `quest_end`, `condition_id`,
         `aura_spell`, `racemask`, `gender`, `autocast`) VALUES
        (95477, 5736, 0, 0, 29419, 0, 0, 0, 2, 1),
        (94567, 5736, 29419, 0, 0, 0, 0, 0, 2, 1),
        (90161, 5736, 29419, 0, 29414, 0, 0, 0, 2, 1),
        (92033, 5736, 29414, 1, 29420, 0, 0, 0, 2, 1),
        (102367, 5736, 0, 0, 0, 57834, 0, 0, 2, 1),
        (100676, 5736, 29421, 0, 29521, 0, 0, 0, 2, 1),
        (84481, 5736, 29521, 1, 29678, 0, 0, 0, 2, 1),
        (105362, 5736, 0, 0, 0, 57842, 0, 0, 2, 1),
        (102614, 5736, 29680, 1, 29775, 0, 0, 0, 2, 1),
        (102615, 5736, 29775, 1, 29784, 0, 0, 0, 2, 1),
        (81742, 5736, 29784, 1, 29785, 0, 0, 0, 2, 1),
        (98392, 5736, 29785, 1, 29786, 0, 0, 0, 2, 1),
        (98433, 5736, 29787, 1, 29790, 0, 0, 0, 2, 1),
        (94680, 5736, 29790, 1, 29792, 0, 0, 0, 2, 1),
        (98564, 5736, 29792, 1, 30589, 0, 0, 0, 2, 1),
        (98920, 5736, 30589, 1, 29798, 0, 0, 0, 2, 1),
        (103339, 5736, 29798, 1, 30767, 0, 0, 0, 2, 1),
        (60922, 5736, 0, 0, 0, 57850, 0, 0, 2, 1),
        (103458, 5736, 30767, 0, 29799, 0, 0, 0, 2, 1),
        (100044, 5736, 29799, 1, 29800, 0, 0, 0, 2, 1),
        (92835, 5736, 29799, 0, 0, 0, 0, 0, 2, 1);

    -- who is hidden from everybody else
    DELETE FROM `creature_addon` WHERE `guid` IN
        (8500043, 8500046, 8500050, 8500055, 8500056, 8500059, 8500060, 8500063,
         8500065, 8500069, 8500070, 8500071, 8500072, 8500077, 8500080, 8500082,
         8500089, 8500163, 8500180, 8500182, 8500198, 8500199, 8500200, 8500216,
         8500349, 8500374, 8500394, 8500647, 8500650, 8500665, 8500671, 8500713,
         8500714, 8500715, 8500720, 8500722, 8500861, 8500929, 8501064, 8501091,
         8501340, 8501360, 8501367, 8501407, 8501408, 8501409, 8501481, 8501483,
         8501491, 8501511, 8501723, 8501777, 8501778, 8501786, 8501790, 8501792,
         8501909, 8501920, 8501925, 8501926, 8501927, 8501928, 8501938, 8501939,
         8501942, 8501954, 8501956, 8501958, 8502018, 8502026, 8502047, 8502127,
         8502154, 8502170, 8502195);
    INSERT INTO `creature_addon`
        (`guid`, `mount`, `bytes1`, `b2_0_sheath`, `b2_1_pvp_state`, `emote`, `moveflags`, `auras`) VALUES
        -- until 29419 is done: on the road
        (8500647, 0, 0, 0, 0, 0, 0, '80797'),
        (8500650, 0, 0, 1, 0, 512, 0, '80797'),
        (8500665, 0, 0, 1, 0, 0, 0, '80797'),
        -- after 29419: Merchant Lorvo and Min Dimwind at the cart
        (8500713, 0, 0, 0, 0, 0, 0, '82358'),
        (8500715, 0, 0, 1, 0, 0, 0, '82358'),
        -- 29414: Aysa beside the cart
        (8500714, 0, 0, 0, 0, 0, 0, '82343'),
        -- 29414 to 29420: Shang Xi at the cave, Aysa in it, Ji in Wu-Song
        (8500722, 0, 0, 0, 0, 0, 0, '126160 85096'),
        (8500671, 0, 0, 1, 0, 27, 0, '85096'),
        (8500720, 0, 1, 1, 0, 0, 0, '85096'),
        -- 29420: Shang Xi beside Ji
        (8500861, 0, 0, 0, 0, 0, 0, '108900 126160 84886'),
        -- 29422 to 29521: Huo in his shrine, Shang Xi in the temple
        (8500929, 0, 50397184, 1, 0, 0, 0, '78718'),
        (8500394, 0, 65536, 1, 0, 0, 0, '108900 126160 78718'),
        -- 29521 to 29678: Aysa, Jojo and Liang at the Singing Pools
        (8501091, 0, 65537, 1, 0, 0, 0, '80852'),
        (8501064, 0, 65536, 1, 0, 461, 0, '80852'),
        (8501340, 0, 65536, 1, 0, 0, 0, '80852'),
        -- 29678 until 29680 is taken: Aysa, Liang and Shu at the Pool of Reflection
        (8501408, 0, 65537, 1, 0, 0, 0, '83305'),
        (8501409, 0, 65536, 1, 0, 0, 0, '83305'),
        (8501407, 0, 65536, 1, 0, 0, 0, '83305'),
        -- 29680 to 29775: Aysa and Liang at the cart, everybody at the farm
        (8501360, 0, 65537, 1, 0, 0, 0, '83323'),
        (8501367, 0, 65536, 1, 0, 0, 0, '83323'),
        (8501481, 0, 65536, 1, 0, 0, 0, '83323'),
        (8501483, 0, 65536, 1, 0, 461, 0, '83323'),
        (8501491, 0, 65536, 1, 0, 0, 0, '107022 83323'),
        (8501511, 0, 65536, 1, 0, 0, 0, '83323'),
        -- 29775 to 29784: Shang Xi in the temple, everybody in Morning Breeze Village
        (8501723, 0, 65536, 1, 0, 0, 0, '108900 126160 84020'),
        (8501786, 0, 65536, 1, 0, 0, 0, '84020'),
        (8501777, 0, 65536, 1, 0, 461, 0, '84020'),
        (8501792, 0, 0, 1, 0, 0, 0, '84020'),
        (8501778, 0, 0, 1, 0, 0, 0, '84020'),
        -- 29784 and 29785: Aysa at the Chamber of Whispers
        (8501790, 0, 65536, 1, 0, 0, 0, '86877'),
        -- 29785 and 29786: Aysa and Dafeng
        (8501920, 0, 65536, 1, 0, 0, 0, '83080'),
        (8501909, 0, 65536, 1, 0, 0, 0, '83080'),
        -- 29787 to 29790: Shang Xi in the Wood of Staves
        (8501954, 0, 0, 1, 0, 0, 0, '84667'),
        -- 29790 to 29792: at the balloon, Shaopai in the temple
        (8501958, 0, 0, 1, 0, 0, 0, '90442'),
        (8501939, 0, 65536, 1, 0, 0, 0, '90442'),
        (8501942, 0, 50331648, 1, 0, 0, 0, '90442'),
        (8501938, 0, 50331648, 1, 0, 0, 0, '90442'),
        (8501956, 0, 0, 1, 0, 0, 0, '90442'),
        (8502018, 0, 0, 1, 0, 0, 0, '90442'),
        (8502127, 0, 65536, 1, 0, 0, 0, '90442'),
        -- 29792 to 30589: the camp in the Pei-Wu Forest
        (8502195, 0, 0, 1, 0, 0, 0, '87237'),
        (8502154, 0, 0, 1, 0, 0, 0, '87237'),
        (8502170, 0, 0, 1, 0, 0, 0, '87237'),
        -- 30589 to 29798: the beach and the wreck
        (8500349, 0, 0, 1, 0, 0, 0, '84957'),
        (8500374, 0, 0, 1, 0, 0, 0, '84957'),
        (8502026, 0, 0, 1, 0, 0, 0, '84957'),
        (8502047, 0, 0, 1, 0, 0, 0, '84957'),
        -- 29798 and 30767: Aysa beside Vordraka
        (8500216, 0, 0, 1, 0, 27, 0, '85813'),
        -- 30767 until 29799 is taken: Ji looks at the wound
        (8500198, 0, 0, 1, 0, 510, 0, '60921'),
        -- 29799: the fight for the wound
        (8500163, 0, 0, 1, 0, 0, 0, '87871'),
        (8500180, 0, 0, 1, 0, 333, 0, '87871'),
        (8500200, 0, 0, 1, 0, 0, 0, '87871'),
        (8500182, 0, 0, 1, 0, 27, 0, '87871'),
        (8500199, 0, 0, 1, 0, 0, 0, '87871'),
        -- 29799 and 29800: Ji at the wound
        (8500089, 0, 0, 1, 0, 0, 0, '87872'),
        -- after 29799: those who are saved
        (8500077, 0, 0, 1, 0, 0, 0, '89954'),
        (8500072, 0, 0, 1, 0, 0, 0, '89954'),
        (8500069, 0, 0, 1, 0, 0, 0, '89954'),
        (8500060, 0, 0, 1, 0, 0, 0, '89954'),
        (8500043, 0, 0, 1, 0, 0, 0, '89954'),
        (8500046, 0, 0, 1, 0, 333, 0, '89954'),
        (8500050, 0, 0, 1, 0, 333, 0, '89954'),
        (8500055, 0, 0, 1, 0, 333, 0, '89954'),
        (8500063, 0, 0, 1, 0, 333, 0, '89954'),
        (8500070, 0, 0, 1, 0, 333, 0, '89954'),
        (8500080, 0, 0, 1, 0, 333, 0, '89954'),
        (8500056, 0, 0, 1, 0, 425, 0, '89954'),
        (8500059, 0, 0, 1, 0, 425, 0, '89954'),
        (8500065, 0, 0, 1, 0, 425, 0, '89954'),
        (8500071, 0, 0, 1, 0, 425, 0, '89954'),
        (8500082, 0, 0, 1, 0, 425, 0, '89954');

    -- these depend on whether a quest is complete, or nobody looks for them: phases
    UPDATE `phase_definitions` SET `condition_id` = 57853, `comment` = 'Master Shang Xi at the bridge from quest 29409 complete until quest 29410 is rewarded'
     WHERE `zoneId` = 5736 AND `entry` = 7;
    DELETE FROM `phase_definitions` WHERE `zoneId` = 5736 AND `entry` BETWEEN 9 AND 16;
    INSERT INTO `phase_definitions`
        (`zoneId`, `entry`, `phasemask`, `phaseId`, `terrainswapmap`, `flags`, `condition_id`, `comment`) VALUES
        (5736, 9, 2, 0, 0, 0, 57863, 'Huo in the temple once quest 29423 is rewarded'),
        (5736, 10, 4, 0, 0, 0, 57866, 'Shu and Wugou in the temple from quest 29775'),
        (5736, 11, 8, 0, 0, 0, 57869, 'Dafeng in the temple from quest 29791'),
        (5736, 12, 16, 0, 0, 0, 57872, 'Everybody in the temple for the choice, from quest 29800'),
        (5736, 13, 32, 0, 0, 0, 57862, 'After the battle for the skies, until quest 29787 is rewarded'),
        (5736, 14, 64, 0, 0, 0, 57856, 'Ji and Aysa fight Zhao-Ren while quest 29786 is not complete'),
        (5736, 15, 128, 0, 0, 0, 57874, 'Master Li Fei beside the shrine, except while he is fought'),
        (5736, 16, 256, 0, 0, 0, 57873, 'Master Li Fei as an opponent while quest 29421 is not complete');
    UPDATE `creature` SET `phaseMask` = 2 WHERE `guid` IN (8501721) AND `map` = 860;
    UPDATE `creature` SET `phaseMask` = 4 WHERE `guid` IN (8501722, 8501724) AND `map` = 860;
    UPDATE `creature` SET `phaseMask` = 8 WHERE `guid` IN (8502128) AND `map` = 860;
    UPDATE `creature` SET `phaseMask` = 16 WHERE `guid` IN (8500000, 8500001, 8500002, 8500003, 8500004) AND `map` = 860;
    UPDATE `creature` SET `phaseMask` = 32 WHERE `guid` IN (8501925, 8501927, 8501928, 8501926) AND `map` = 860;
    UPDATE `creature` SET `phaseMask` = 64 WHERE `guid` IN (8501923, 8501924) AND `map` = 860;
    UPDATE `creature` SET `phaseMask` = 128 WHERE `guid` IN (8500919) AND `map` = 860;
    UPDATE `creature` SET `phaseMask` = 256 WHERE `guid` IN (8502248) AND `map` = 860;
    -- Zhao-Ren (55786) speaks through Aysa, so he has to share her phase
    UPDATE `creature` SET `phaseMask` = 65 WHERE `guid` = 8501922 AND `map` = 860;

    -- Ji takes back quest 29799 where he has fought
    DELETE FROM `quest_relations` WHERE `actor` = 0 AND `entry` = 57739 AND `quest` = 29799 AND `role` = 1;
    INSERT INTO `quest_relations` (`actor`, `entry`, `quest`, `role`) VALUES (0, 57739, 29799, 1);

    INSERT INTO `db_version`
        (`version`, `structure`, `content`, `description`, `comment`) VALUES
        (23, 4, 20, 'Wandering_Isle_Story_Copies',
         'The people of the Wandering Isle move on with the story');

    COMMIT;

    SELECT '* UPDATE COMPLETE *' AS `Status`, '23.04.020' AS `Database version`;
END main$$

DELIMITER ;

CALL `update_mangos`();
DROP PROCEDURE IF EXISTS `update_mangos`;
