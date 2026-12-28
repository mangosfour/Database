-- The scenes of the Wandering Isle: 15 quests that could not be finished, because
-- their credit comes from events. Needs the ScriptDev3 scripts named below.
-- Places, times and lines: ProjectSkyfire's scripts of the island.
--
-- npc_spellclick_spells and spell_script_target are MyISAM: every statement can
-- be repeated if a later one fails.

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

    IF v_version = 23 AND v_structure = 4 AND v_content = 4 THEN
        SELECT '* UPDATE SKIPPED *' AS `Status`,
               '23.04.004 is already current' AS `Detail`;
        LEAVE main;
    END IF;

    IF v_version IS NULL OR v_version <> 23 OR v_structure <> 4 OR v_content <> 3 THEN
        SELECT '* UPDATE FAILED *' AS `Status`,
               'database version must be exactly 23.04.003' AS `Failed gate`;
        LEAVE main;
    END IF;

    START TRANSACTION;

    -- The scripts of ScriptDev3.
    DELETE FROM `script_binding` WHERE `ScriptName` IN (
        'at_pool_of_reflection', 'at_wandering_isle_gate', 'npc_aysa_gate',
        'npc_aysa_meditation', 'npc_aysa_thorn', 'npc_aysa_tushui',
        'npc_aysa_tushui_guide', 'npc_dafeng', 'npc_frightened_winds',
        'npc_huo', 'npc_huo_follower', 'npc_injured_sailor', 'npc_ji_wound',
        'npc_living_air', 'npc_master_shang_xi_staves',
        'npc_master_shang_xi_temple', 'npc_min_dimwind',
        'npc_shang_xi_balloon', 'npc_shang_xi_balloon_ride',
        'npc_shu_farmstead', 'npc_shu_pool', 'npc_trapped_healer',
        'npc_wound_healer', 'spell_fan_the_flames', 'spell_summon_living_air');
    INSERT INTO `script_binding` (`type`, `ScriptName`, `bind`, `data`) VALUES
        (0, 'npc_min_dimwind', 54855, 0),
        (0, 'npc_aysa_tushui', 54567, 0),
        (0, 'npc_aysa_tushui_guide', 59652, 0),
        (0, 'npc_aysa_meditation', 59642, 0),
        (4, 'spell_summon_living_air', 106299, 0),
        (0, 'npc_living_air', 54631, 0),
        (4, 'spell_fan_the_flames', 102522, 1),
        (0, 'npc_huo', 54787, 0),
        (0, 'npc_huo_follower', 54958, 0),
        (0, 'npc_master_shang_xi_temple', 54786, 0),
        (3, 'at_pool_of_reflection', 7783, 0),
        (0, 'npc_shu_pool', 65493, 0),
        (0, 'npc_shu_farmstead', 55556, 0),
        (0, 'npc_dafeng', 55592, 0),
        (0, 'npc_frightened_winds', 55665, 0),
        (0, 'npc_master_shang_xi_staves', 55672, 0),
        (0, 'npc_shang_xi_balloon', 55918, 0),
        (0, 'npc_shang_xi_balloon_ride', 55649, 0),
        (3, 'at_wandering_isle_gate', 7709, 0),
        (3, 'at_wandering_isle_gate', 7710, 0),
        (0, 'npc_aysa_gate', 59986, 0),
        (0, 'npc_injured_sailor', 55999, 0),
        (0, 'npc_aysa_thorn', 56416, 0),
        (0, 'npc_ji_wound', 57739, 0),
        (0, 'npc_wound_healer', 60834, 0),
        (0, 'npc_wound_healer', 60878, 0),
        (0, 'npc_trapped_healer', 60770, 0),
        (0, 'npc_trapped_healer', 60877, 0);

    DELETE FROM `script_texts` WHERE `entry` BETWEEN -1860065 AND -1860000;
    INSERT INTO `script_texts`
        (`entry`, `content_default`, `sound`, `type`, `language`, `emote`, `comment`) VALUES
        (-1860000, 'Master Shang has trained you well. Thank you, friend!',
         0, 0, 0, 0, 'min SAY_THANKS'),
        (-1860001, 'I couldn''t have fought them off alone. Now, if you''ll excuse me, I should go find my cart.',
         0, 0, 0, 0, 'min SAY_FIND_CART'),
        (-1860002, 'Cart!',
         0, 1, 0, 0, 'min YELL_CART'),
        (-1860003, 'Hello, cart. Still upside-downed, I see.',
         0, 0, 0, 0, 'min SAY_HELLO_CART'),
        (-1860004, 'Look out! Its friendses are coming!',
         0, 1, 0, 0, 'scamp YELL_FRIENDS'),
        (-1860005, 'Run away!',
         0, 1, 0, 0, 'scamp YELL_RUN'),
        (-1860006, 'Meet me up in the cave if you would, friend.',
         27397, 0, 0, 0, 'aysa SAY_MEET_ME'),
        (-1860007, 'Keep those creatures at bay while I meditate. We''ll soon have the answers we seek.',
         27398, 0, 0, 0, 'aysa SAY_KEEP_AT_BAY'),
        (-1860008, 'And so our path lays before us. Speak to Master Shang Xi, he will tell you what comes next.',
         27399, 0, 0, 0, 'aysa SAY_PATH'),
        (-1860009, 'Master Li Fei''s voice echoes, "The way of the Tushui... enlightenment through patience and meditation... the principled life."',
         0, 2, 0, 0, 'li fei EMOTE_1'),
        (-1860010, 'Master Li Fei''s voice echoes, "It is good to see you again, Aysa. You''ve come with respect, and so I shall give you the answers you seek."',
         0, 2, 0, 0, 'li fei EMOTE_2'),
        (-1860011, 'Master Li Fei''s voice echoes, "Huo, the spirit of fire, is known for his hunger. He wants for tinder to eat. He needs the caress of the wind to rouse him."',
         0, 2, 0, 0, 'li fei EMOTE_3'),
        (-1860012, 'Master Li Fei''s voice echoes, "If you find these things and bring them to his cave, on the far side of Wu-Song Village, you will face a challenge within."',
         0, 2, 0, 0, 'li fei EMOTE_4'),
        (-1860013, 'Master Li Fei''s voice echoes, "Overcome that challenge, and you shall be graced by Huo''s presence. Rekindle his flame, and if your spirit is pure, he shall follow you."',
         0, 2, 0, 0, 'li fei EMOTE_5'),
        (-1860014, 'Master Li Fei''s voice echoes, "Go, children. We shall meet again very soon."',
         0, 2, 0, 0, 'li fei EMOTE_6'),
        (-1860015, 'Master Li Fei fades away.',
         0, 2, 0, 0, 'li fei EMOTE_FADES'),
        (-1860016, 'Welcome, Huo. The people have missed your warmth.',
         27788, 0, 0, 0, 'shang xi SAY_WELCOME_HUO'),
        (-1860017, 'You have conquered every challenge I put before you, $n. You have found Huo and brought him safely to the temple.',
         27789, 0, 0, 0, 'shang xi SAY_CONQUERED'),
        (-1860018, 'There is a much larger problem we face now, my students. Shen-zin Su is in pain. If we do not act, the very land on which we stand could die, and all of us with it.',
         27790, 0, 0, 0, 'shang xi SAY_PROBLEM'),
        (-1860019, 'We need to speak to Shen-zin Su and discover how to heal it. And to do that, we need the four elemental spirits returned. Huo was the first.',
         27791, 0, 0, 0, 'shang xi SAY_SPIRITS'),
        (-1860020, 'Ji, I''d like you to go to the Dai-Lo Farmstead in search of Wugou, the spirit of earth.',
         27792, 0, 0, 0, 'shang xi SAY_JI'),
        (-1860021, 'Aysa, I want you to go to the Singing Pools to find Shu, the spirit of water.',
         27793, 0, 0, 0, 'shang xi SAY_AYSA'),
        (-1860022, 'And $n, you shall be the hand that guides us all. Speak with me for a moment before you join Aysa at the Singing Pools to the east.',
         27794, 0, 0, 0, 'shang xi SAY_YOU'),
        (-1860023, 'On it!',
         27306, 0, 0, 0, 'ji SAY_ON_IT'),
        (-1860024, 'Yes master.',
         27406, 0, 0, 0, 'aysa SAY_YES_MASTER'),
        (-1860025, 'I have to admit, that looked pretty fun!',
         27394, 0, 0, 0, 'aysa SAY_PRETTY_FUN'),
        (-1860026, 'Dafeng! What''s wrong? Why are you hiding back here?',
         0, 0, 0, 0, 'aysa SAY_DAFENG'),
        (-1860027, 'For 3,000 years, we have passed the knowledge of our people down. Elder to youth. Master to student.',
         0, 0, 0, 0, 'shang xi SAY_STAVES_1'),
        (-1860028, 'Every elder reaches the day where he must pass on and plant his stave with the staves of his ancestors. Today is the day when my staff joins these woods.',
         0, 0, 0, 0, 'shang xi SAY_STAVES_2'),
        (-1860029, '$n, our people have lived the wholes of their lives on this great turtle, Shen-zin Su, but not in hundreds of years has anyone spoken to him.',
         0, 0, 0, 0, 'shang xi SAY_STAVES_3'),
        (-1860030, 'Now Shen-zin Su is ill, and we are all in danger. With the help of the elements, you will break the silence. You will speak to him.',
         0, 0, 0, 0, 'shang xi SAY_STAVES_4'),
        (-1860031, 'Aysa and Ji have retrieved the spirits and brought them here. You are to go with them, speak to the great Shen-zin Su, and do what must be done to save our people.',
         0, 0, 0, 0, 'shang xi SAY_STAVES_5'),
        (-1860032, 'You''ve come far, my young student. I see within you a great hero. I leave the fate of this land to you.',
         0, 0, 0, 0, 'shang xi SAY_STAVES_6'),
        (-1860033, '$n, where''s Master Shang?',
         27297, 0, 0, 0, 'ji SAY_BALLOON_1'),
        (-1860034, '...Ji, they were in the Wood of Staves. You know where Master Shang is now.',
         27431, 0, 0, 0, 'aysa SAY_BALLOON_2'),
        (-1860035, 'Bah, let a pandaren hope, would you? I''m going to miss the old man.',
         27298, 0, 0, 0, 'ji SAY_BALLOON_3'),
        (-1860036, 'Ji, be respectful when we speak to Shen-zin Su.',
         27432, 0, 0, 0, 'aysa SAY_BALLOON_4'),
        (-1860037, 'When am I not respectful? You hurt me, Aysa.',
         27299, 0, 0, 0, 'ji SAY_BALLOON_5'),
        (-1860038, 'I might if you embarrass us.',
         27433, 0, 0, 0, 'aysa SAY_BALLOON_6'),
        (-1860039, 'Shen-zin Su, we are the descendants of Liu Lang. We''ve sensed your pain, and we want to help.',
         27434, 1, 0, 0, 'aysa SAY_BALLOON_7'),
        (-1860040, 'What ails you Shen-zin Su? What can we do?',
         27435, 1, 0, 0, 'aysa SAY_BALLOON_8'),
        (-1860041, 'I am in pain, but it warms my heart that Liu Lang''s grandchildren have not forgotten me.',
         27822, 0, 0, 0, 'shen-zin su SAY_BALLOON_9'),
        (-1860042, 'There is a thorn in my side. I cannot remove it.',
         27823, 0, 0, 0, 'shen-zin su SAY_BALLOON_10'),
        (-1860043, 'The pain is unbearable, and I can no longer swim straight.',
         27824, 0, 0, 0, 'shen-zin su SAY_BALLOON_11'),
        (-1860044, 'Please grandchildren, can you remove this thorn? I cannot do so on my own.',
         27825, 0, 0, 0, 'shen-zin su SAY_BALLOON_12'),
        (-1860045, 'Of course, Shen-zin Su! But your shell is large, and I do not know where this thorn could be.',
         27436, 1, 0, 0, 'aysa SAY_BALLOON_13'),
        (-1860046, 'It is in the forest where your feet do not walk. Continue along the mountains and you will find it.',
         27826, 0, 0, 0, 'shen-zin su SAY_BALLOON_14'),
        (-1860047, 'We will find it, and we will remove it. You have our word!',
         27437, 1, 0, 0, 'aysa SAY_BALLOON_15'),
        (-1860048, 'Thank you, grandchildren.',
         27827, 0, 0, 0, 'shen-zin su SAY_BALLOON_16'),
        (-1860049, 'A thorn? And I left my tweezers at home.',
         27300, 0, 0, 0, 'ji SAY_BALLOON_17'),
        (-1860050, 'How could such a thing cause pain to something so large?',
         27301, 0, 0, 0, 'ji SAY_BALLOON_18'),
        (-1860051, 'We''ll know soon enough.',
         27438, 0, 0, 0, 'aysa SAY_BALLOON_19'),
        (-1860052, 'Are you seeing what I''m seeing?! Is that a boat?!',
         27302, 0, 0, 0, 'ji SAY_BALLOON_20'),
        (-1860053, 'It is a boat... a whole airship! That''s a bigger thorn than I was expecting.',
         27439, 0, 0, 0, 'aysa SAY_BALLOON_21'),
        (-1860054, 'And those aren''t pandaren down there. They''ve got no fur.',
         27303, 0, 0, 0, 'ji SAY_BALLOON_22'),
        (-1860055, 'Someone has crashed into our island. Removing this thorn may be more complicated than we thought.',
         27440, 0, 0, 0, 'aysa SAY_BALLOON_23'),
        (-1860056, 'We should let Elder Shaopai know and then plan our next move.',
         27441, 0, 0, 0, 'aysa SAY_BALLOON_24'),
        (-1860057, '$n''s here. Let''s go.',
         0, 0, 0, 0, 'aysa SAY_LETS_GO'),
        (-1860058, 'Wha...',
         0, 0, 0, 0, 'aysa SAY_WHA'),
        (-1860059, 'The gate is jammed.',
         0, 0, 0, 0, 'aysa SAY_JAMMED'),
        (-1860060, 'Let me try.',
         0, 0, 0, 0, 'ji SAY_LET_ME_TRY'),
        (-1860061, 'Did they prop this door up against a boulder? It won''t budge!',
         0, 0, 0, 0, 'ji SAY_BOULDER'),
        (-1860062, 'Well done, Jojo!',
         0, 0, 0, 0, 'ji SAY_WELL_DONE'),
        (-1860063, 'Thank you for the timely rescue, hero.',
         0, 0, 0, 0, 'sailor SAY_THANKS'),
        (-1860064, 'Thank you for the help. I''ll go help with the wound.',
         0, 0, 0, 0, 'healer SAY_FREED'),
        (-1860065, 'There are healers under some of the wreckage! Get them free.',
         0, 0, 0, 0, 'ji SAY_HEALERS');

    -- The injured sailors (29794) can be clicked: the player becomes their mount.
    UPDATE `creature_template` SET `NpcFlags` = `NpcFlags` | 16777216 WHERE `Entry` = 55999;
    DELETE FROM `npc_spellclick_spells` WHERE `npc_entry` = 55999;
    INSERT INTO `npc_spellclick_spells`
        (`npc_entry`, `spell_id`, `quest_start`, `quest_start_active`, `quest_end`,
         `cast_flags`, `condition_id`) VALUES
        (55999, 129340, 29794, 1, 29794, 1, 0);

    -- Quest givers and trapped healers (30767, 29799) at the wreck: the sea creatures
    -- around them must not kill them.
    UPDATE `creature_template` SET `UnitFlags` = `UnitFlags` | 512
        WHERE `Entry` IN (56416, 56418, 60770, 60877);

    -- Wugou (29774) sleeps until Shu splashes him.
    UPDATE `creature_template_addon` SET `auras` = '107022' WHERE `entry` = 55539;
    DELETE FROM `spell_script_target` WHERE `entry` = 118027;
    INSERT INTO `spell_script_target` (`entry`, `type`, `targetEntry`, `inverseEffectMask`) VALUES
        (118027, 1, 55539, 0);

    -- One door in each gate (29792), closed until the scene opens it.
    DELETE FROM `gameobject` WHERE `guid` = 600563 AND `id` = 211282;
    UPDATE `gameobject` SET `id` = 211298, `state` = 1
        WHERE `guid` = 600570 AND `id` = 211283;

    -- Quests that were offered before the story had come to them.
    UPDATE `quest_template` SET `PrevQuestId` = 29521 WHERE `entry` = 29662;
    UPDATE `quest_template` SET `PrevQuestId` = 29796 WHERE `entry` = 29665;
    UPDATE `quest_template` SET `PrevQuestId` = 29791 WHERE `entry` = 29792;
    UPDATE `quest_template` SET `PrevQuestId` = 30589 WHERE `entry` = 29793;
    UPDATE `quest_template` SET `PrevQuestId` = 29796 WHERE `entry` = 29794;
    UPDATE `quest_template` SET `PrevQuestId` = 29792 WHERE `entry` = 29795;
    UPDATE `quest_template` SET `PrevQuestId` = 29793 WHERE `entry` = 29796;
    UPDATE `quest_template` SET `PrevQuestId` = 29796 WHERE `entry` = 29797;
    UPDATE `quest_template` SET `PrevQuestId` = 30767 WHERE `entry` = 29799;
    UPDATE `quest_template` SET `PrevQuestId` = 29795 WHERE `entry` = 30589;
    UPDATE `quest_template` SET `PrevQuestId` = 30589 WHERE `entry` = 30590;
    UPDATE `quest_template` SET `PrevQuestId` = 29792 WHERE `entry` = 30591;

    INSERT INTO `db_version`
        (`version`, `structure`, `content`, `description`, `comment`) VALUES
        (23, 4, 4, 'Wandering Isle Scenes',
         'Scripts, texts and gates of 15 quests of the Pandaren starting area');

    COMMIT;

    SELECT '* UPDATE COMPLETE *' AS `Status`, '23.04.004' AS `Database version`;
END main$$

DELIMITER ;

CALL `update_mangos`();
DROP PROCEDURE IF EXISTS `update_mangos`;
