#!/usr/bin/env lua

require "wowTest"

test.outFileName = "testOut.xml"
test.coberturaFileName = "../coverage.xml"
test.coverageReportPercent = true
-- myLocale = "esES"  -- wowStubs lets me set my locale

ParseTOC( "../src/CritterEmote.toc" )
CritterEmoteResponseEditFrame_EditScrollFrame_EditBox = CreateFrame( "EditBox" )
WorldFrame = CreateFrame("Frame")
WorldFrame.HookScript = function() end

function test.before()
	Units["target"] = nil
	CritterEmote.Test_emotes = { "mutters something." }
	CritterEmote_ResponseEmotesPatches = {}
	chatLog = {}
	CritterEmote.emoteToSend = nil
	CritterEmote_Variables.enabled = true
	CritterEmote_Variables.logLevel = CritterEmote.Debug
	CritterEmote.OnLoad()
end
function test.after()
	-- test.dump(chatLog)
end

function test.test_do_emote_no_target()
	-- with no targeted critter, an emote does not set emoteToSend
	-- OnUpdate takes care of posting this later.
	Units["target"] = nil
	CritterEmote.OnEmote("SILLY", "")
	assertIsNil( CritterEmote.emoteToSend )
end
function test.test_do_emote_target_self()
	Units["target"] = Units["player"]
	CritterEmote.OnEmote("TRAIN", "")
	assertIsNil( CritterEmote.emoteToSend )
end
function test.notest_do_emote_target_critter()
	Units["target"] = {
		["name"] = "pet",
		["realm"] = "not sure what this should be",
		["creatureTypeID"] = 14,
	}
	C_TooltipInfo.data = {
		["target"] = {
			["lines"] = {
				{ ["leftText"] = Units.player.name.."'s pet" },
			}
		}
	}
	-- CritterEmote_Variables.Categories = { Test = true }
	CritterEmote.OnEmote("SING", "")
	assertEquals( ": CustomPetName sings with you.", CritterEmote.emoteToSend )
end
function test.test_onUpdate_randomEnabled_sets_emoteToSend()
	CritterEmote_Variables.enabled = true
	CritterEmote_Variables.randomEnabled = true
	isInCombat = false
	CritterEmote.lastUpdate = 0  -- force update
	CritterEmote_Variables.Categories.General = true
	CritterEmote.OnUpdate()
	if not CritterEmote.emoteToSend then
		test.dump(chatLog)
	end
	assertTrue( CritterEmote.emoteToSend )  -- this should be set, to be posted later
	assertAlmostEquals( time(), CritterEmote.lastUpdate, nil, nil, 1 ) -- should set the time.
end
function test.test_onUpdate_sends_emoteToSend()
	CritterEmote_Variables.enabled = true
	CritterEmote.lastUpdate = time()
	CritterEmote.emoteToSend = "Looks around for parachuting ninjas."
	--CritterEmote.OnUpdate(1)
	CritterEmote.OnKeyDown(CritterEmoteFrame)
	assertEquals( "Looks around for parachuting ninjas.", chatLog[#chatLog].msg )
end
function test.test_GetEmoteMessage()
	local emoteToSend = CritterEmote.GetEmoteMessage("CHEER","petName","customName")
	-- test.dump(chatLog)
	assertEquals( "Celebrates!", emoteToSend )
end
function test.notest_noCritterEmote_()
	local prefix = "CritterEmote_"
	local badThings = {}
	-- test.dump(_G)
	for n, v in pairs(_G) do
		if n:sub(1, #prefix) == prefix then
			badThings[n] = type(v)
		end
	end
	badThings.CritterEmote_SLUG = nil
	badThings.CritterEmote_Variables = nil
	badThings.CritterEmote_TypeValues = nil
	badThings.CritterEmote_CharacterVariables = nil
	test.dump(badThings)
	local count = 0
	for k, v in pairs(badThings) do
		count = count + 1
	end
	assertTrue( count <= 0 )
end
function test.test_slashCommand_help()
	CritterEmote.SlashHandler("help")
end
function test.test_slashCommand_turnOff()
	CritterEmote_Variables.enabled = true
	CritterEmote.SlashHandler("off")
	assertFalse(CritterEmote_Variables.enabled)
end
function test.test_slashCommand_turnOn()
	CritterEmote_Variables.enabled = false
	CritterEmote.SlashHandler("on")
	assertTrue(CritterEmote_Variables.enabled)
end
function test.test_slashCommand_info_enabled()
	CritterEmote_Variables.enabled = true
	CritterEmote.SlashHandler("info")
end
function test.test_slashCommand_info_disabled()
	CritterEmote_Variables.enabled = false
	CritterEmote.SlashHandler("info")
end
function test.test_slashCommand_random_on()
	CritterEmote_Variables.randomEnabled = false
	CritterEmote.SlashHandler("random ON")
	assertTrue(CritterEmote_Variables.randomEnabled)
end
function test.test_slashCommand_random_off()
	CritterEmote_Variables.randomEnabled = true
	CritterEmote.SlashHandler("random off")
	assertFalse(CritterEmote_Variables.randomEnabled)
end
function test.test_slashCommand_random_noFlag()
	CritterEmote_Variables.randomEnabled = true
	CritterEmote.SlashHandler("random")
	assertTrue(CritterEmote_Variables.randomEnabled)
end
function test.test_slashCommand_debug()
	CritterEmote_Variables.logLevel = 3
	CritterEmote.SlashHandler("debug")
	assertEquals( 4, CritterEmote_Variables.logLevel )
	assertEquals( "|cff00ff00Critter Emote> |rLog level is now set to Error, Warn, Info, Debug", chatLog[#chatLog].msg )
end
function test.test_slashCommand_verbose_to_Error()
	CritterEmote_Variables.logLevel = 3
	CritterEmote.SlashHandler("verbose")
	assertEquals( 1, CritterEmote_Variables.logLevel )
	assertEquals( "|cff00ff00Critter Emote> |rLog level is now set to Error", chatLog[#chatLog].msg )
end
function test.test_slashCommand_verbose_to_Info()
	CritterEmote_Variables.logLevel = 2
	CritterEmote.SlashHandler("verbose")
	assertEquals( 3, CritterEmote_Variables.logLevel )
	assertEquals( "|cff00ff00Critter Emote> |rLog level is now set to Error, Warn, Info", chatLog[#chatLog].msg )
end
function test.test_slashCommand_noCommand()
	-- this should post a random emote
	CritterEmote_Variables.enabled = true
	CritterEmote_Variables.randomEnabled = true
	CritterEmote_Variables.Categories.Test = true
	CritterEmote.SlashHandler()
	assertTrue(CritterEmote.emoteToSend)
end
function test.test_slashCommand_withMessage()
	-- this should post a random emote
	CritterEmote_Variables.enabled = true
	CritterEmote_Variables.randomEnabled = true
	CritterEmote.SlashHandler("Oh SNAP!")
	assertEquals(": CustomPetName Oh SNAP!", CritterEmote.emoteToSend)
end
function test.notest_slashCommand_categorysFromList_1()
	CritterEmote_Variables.Categories.General = true
	CritterEmote.SlashHandler("disable general")
	assertFalse(CritterEmote_Variables.Categories.General, "CritterEmote_Variables.Categories General should be false")
end
function test.notest_slashCommand_categorysFromList_2()
	CritterEmote_Variables.Categories.Silly = true
	CritterEmote.SlashHandler("disable silly")
	assertFalse(CritterEmote_Variables.Categories.Silly)
end
function test.notest_slashCommand_categorysFromList_3()
	CritterEmote_Variables.Categories.Song = true
	CritterEmote.SlashHandler("disable song")
	assertFalse(CritterEmote_Variables.Categories.Song)
end
function test.notest_slashCommand_categorysFromList_4()
	CritterEmote_Variables.Categories.Location = false
	CritterEmote.SlashHandler("enable location")
	assertTrue(CritterEmote_Variables.Categories.Location)
end
function test.notest_slashCommand_categorysFromList_5()
	CritterEmote_Variables.Categories.Holiday = false
	CritterEmote.SlashHandler("enable holiday")
	assertTrue(CritterEmote_Variables.Categories.Holiday)
end
function test.notest_slashCommand_categorysFromList_6()
	CritterEmote_Variables.Categories.PVP = false
	CritterEmote.SlashHandler("enable pvp")
	assertTrue(CritterEmote_Variables.Categories.PVP)
end
function test.test_slashCommand_noCommandForcesRandom()
	CritterEmote.lastUpdate = time()
	CritterEmote.SlashHandler("")
	assertEquals(0,CritterEmote.lastUpdate)
end
function test.test_emote_with_target()
	Units["target"] = {
		["name"] = "World NPC",
		["realm"] = "not sure what this should be",
		["creatureTypeID"] = 1,
	}
	CritterEmote_Variables.Categories.Target = true
	assertTrue( CritterEmote.GetRandomEmote() )
end
function test.test_additive_withNoDefault_customName()
	CritterEmote.Test_emotes[1]= nil
	CritterEmote.Test_emotes["Frank"] = { "sings a mournful melody.", }
	CritterEmote_Variables.Categories = { Test = true }
	local emote = CritterEmote.GetRandomEmote(214, "Squire", "Frank")
	assertEquals( "sings a mournful melody.", emote )
end
function test.test_additive_withNoDefault_normalName()
	CritterEmote.Test_emotes[1]= nil
	CritterEmote.Test_emotes["Squire"] = { "looks busy.", }
	CritterEmote_Variables.Categories = { Test = true }
	local emote = CritterEmote.GetRandomEmote(214, "Squire", "Frank")
	assertEquals( "looks busy.", emote )
end
function test.test_additive_withNoDefault_personality()
	CritterEmote.Test_emotes[1]= nil
	CritterEmote.Test_emotes["humanoid"] = { "picks their nose.", }
	CritterEmote_Variables.Categories = { Test = true }
	local emote = CritterEmote.GetRandomEmote(214, "Squire", "Frank")
	assertEquals( "picks their nose.", emote )
end
function test.test_additive_withNoDefault_picksMostSpecific()
	CritterEmote.Test_emotes[1]= nil
	CritterEmote.Test_emotes["Frank"] = { "sings a mournful melody.", }
	CritterEmote.Test_emotes["Squire"] = { "looks busy.", }
	CritterEmote.Test_emotes["humanoid"] = { "picks their nose.", }
	CritterEmote_Variables.Categories = { Test = true }
	local emote = CritterEmote.GetRandomEmote(214, "Squire", "Frank")
	assertEquals( "sings a mournful melody.", emote )
end
function test.test_additive_withDefault_noExtraMatch()
	CritterEmote.Test_emotes["Frank"] = { "sings a mournful melody.", }
	CritterEmote.Test_emotes["Squire"] = { "looks busy.", }
	CritterEmote.Test_emotes["humanoid"] = { "picks their nose.", }
	CritterEmote_Variables.Categories = { Test = true }
	local emote = CritterEmote.GetRandomEmote("None", "None", 4)
	assertEquals( "mutters something.", emote )
end
function test.test_GetRandomEmote_noParameters()
	-- should still work
	CritterEmote_Variables.Categories = { Test = true }
	local emote = CritterEmote.GetRandomEmote()
	assertEquals( "mutters something.", emote )
end
--------------
function test.test_UI_01()
	CritterEmote.SlashHandler("edit")
end
function test.test_UI_Edit_PopulateEditBox_noPatchInfo()
	CritterEmote.EmoteResponses["ABSENT"] = {
		default = { "blinks at you.", },
		["Frank"] = { "breaks into dance.", },
	}
	CritterEmote_ResponseEmotesPatches = {}
	CritterEmote.editGroup = "default"
	CritterEmote.editEmote = "ABSENT"
	CritterEmote.Edit_PopulateEditBox()
	assertEquals("blinks at you.", CritterEmoteResponseEditFrame_EditScrollFrame_EditBox.textValue)
end
function test.test_UI_Edit_PopulateEditBox_withPatchInfo_removeAll()
	CritterEmote.EmoteResponses["ABSENT"] = {
		default = { "blinks at you.", "stares at you." },
		["Frank"] = { "breaks into dance.", },
	}
	CritterEmote_ResponseEmotesPatches = {
		ABSENT = {
			default = { remove = {"blinks at you.", "stares at you."}, },
		},
	}
	CritterEmote.editGroup = "default"
	CritterEmote.editEmote = "ABSENT"
	CritterEmote.Edit_PopulateEditBox()
	assertEquals("", CritterEmoteResponseEditFrame_EditScrollFrame_EditBox.textValue)
end
function test.test_UI_Edit_PopulateEditBox_withPatchInfo_removeOne()
	CritterEmote.EmoteResponses["ABSENT"] = {
		default = { "blinks at you.", "stares at you." },
		["Frank"] = { "breaks into dance.", },
	}
	CritterEmote_ResponseEmotesPatches = {
		ABSENT = {
			default = {
				remove = { "blinks at you.", },
			},
		},
	}
	CritterEmote.editGroup = "default"
	CritterEmote.editEmote = "ABSENT"
	CritterEmote.Edit_PopulateEditBox()
	assertEquals("stares at you.", CritterEmoteResponseEditFrame_EditScrollFrame_EditBox.textValue)
end
function test.test_UI_Edit_PopulateEditBox_withPatchInfo_removeAll_addOne()
	CritterEmote.EmoteResponses["ABSENT"] = {
		default = { "blinks at you.", "stares at you." },
		["Frank"] = { "breaks into dance.", },
	}
	CritterEmote_ResponseEmotesPatches = {
		ABSENT = {
			default = {
				remove = { "blinks at you.", "stares at you.", },
				add = { "studies for the test.", }
			},
		},
	}
	CritterEmote.editGroup = "default"
	CritterEmote.editEmote = "ABSENT"
	CritterEmote.Edit_PopulateEditBox()
	assertEquals("studies for the test.", CritterEmoteResponseEditFrame_EditScrollFrame_EditBox.textValue)
end
function test.test_UI_Edit_SaveEditBox_newPatchInfo_extraEmote()
	CritterEmote.EmoteResponses["ABSENT"] = {
		default = { "blinks at you.", "stares at you." },
		["Frank"] = { "breaks into dance.", },
	}
	CritterEmote.editGroup = "default"
	CritterEmote.editEmote = "ABSENT"
	CritterEmote_ResponseEmotesPatches = {}

	CritterEmoteResponseEditFrame_EditScrollFrame_EditBox.textValue = "blinks at you.\nstares at you.\ntaps your shoulder."
	CritterEmote.Edit_SaveEmotes()
	assertEquals( "taps your shoulder.", CritterEmote_ResponseEmotesPatches.ABSENT.default.add[1] )
end
function test.test_UI_Edit_SaveEditBox_newPatchInfo_removeEmote()
	CritterEmote.EmoteResponses["ABSENT"] = {
		default = { "blinks at you.", "stares at you." },
		["Frank"] = { "breaks into dance.", },
	}
	CritterEmote.editGroup = "default"
	CritterEmote.editEmote = "ABSENT"
	CritterEmote_ResponseEmotesPatches = {}

	CritterEmoteResponseEditFrame_EditScrollFrame_EditBox.textValue = "stares at you."
	CritterEmote.Edit_SaveEmotes()
	assertEquals( "blinks at you.", CritterEmote_ResponseEmotesPatches.ABSENT.default.remove[1] )
end
function test.test_GetEmoteMessage_withPatch()
	CritterEmote_ResponseEmotesPatches = {
		CHEER = {
			default = {
				remove = { "Celebrates!", },
				add = { "nods.", },
			}
		}
	}
	local emoteToSend = CritterEmote.GetEmoteMessage("CHEER","petName","customName")
	-- test.dump(chatLog)
	assertEquals( "nods.", emoteToSend )
end
function test.test_player_targets_pet_with_target_expansion()

end

test.run()
