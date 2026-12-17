# Features

## 120107 emote problems

https://github.com/amnon89/GearMeter/issues/162


local pendingEmote, pendingTime
local EXPIRE = 30 -- seconds; drop stale emotes

local function TrySendPending()
    if pendingEmote and GetTime() - pendingTime <= EXPIRE then
        C_ChatInfo.SendChatMessage(pendingEmote, "EMOTE")
    end
    pendingEmote = nil
end

-- Key presses: catch them without swallowing them
local keyCatcher = CreateFrame("Frame", nil, UIParent)
keyCatcher:SetPropagateKeyboardInput(true) -- keys still reach the game
keyCatcher:EnableKeyboard(false)
keyCatcher:SetScript("OnKeyDown", function(self)
    TrySendPending()
    if not InCombatLockdown() then self:EnableKeyboard(false) end
end)

-- Mouse clicks on the game world
WorldFrame:HookScript("OnMouseDown", TrySendPending)

function CritterEmote:QueueEmote(text)
    pendingEmote, pendingTime = text, GetTime()
    if not InCombatLockdown() then keyCatcher:EnableKeyboard(true) end
end


if IsInInstance() then
    C_ChatInfo.SendChatMessage(CritterEmote.emoteToSend, "EMOTE")
else
    CritterEmote:QueueEmote(CritterEmote.emoteToSend)
end





## #2:  %t should be expanded to either the player, or player's target if NOT the pet.

If you target a pet, and the pets does an emote with %t in it, the pet emotes itself.
Change this to have the pet emote the player if the pet is targeted.


## CustomResponseEmotes

This is a rethink from DropDowns

> Using dropdowns for pets, the user can custom configure each pet, or pet personality, for emote response emotes.

> MENU_PET_COLLECTION_PET is the tag for the default UI

Modifing the drop downs will be difficult because of how Rematch did their UI.

Create a UI with a pet portrait, ad dropdown and a scrollable text box.

## FlexibleCategories

This is to allow flexible categories.
To start, look for any entry in the CritterEmote table with a name like `CategoryName_emotes`.
It should be an array type of table.
It can have an [init] function, to determine what it needs to do to be ready to be used (see example below).
It can have a [pick] function, to figure out what to do to pick an emote.

If neither of those functions are present, then no [init] is called, and a built-in [pick] function will be called on the table.
The built-in [pick] will assume that the table is an array of strings.

An example of the [init] function might be for the Holiday emotes, which have a seperate array for each holiday to respond to.
Though, thinking of this, the [pick] might be a better way of doing it.

## TargetEmotes

Allow the pet the chance to use target based emotes.
These should only fire if the player has a target.
