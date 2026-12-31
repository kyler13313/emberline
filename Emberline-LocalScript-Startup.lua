-- Emberline Published Experience edition.
-- Put this LocalScript in StarterPlayer > StarterPlayerScripts.
-- When placed in StarterPlayerScripts, Emberline creates its own ScreenGui in PlayerGui.

-- Wait for the client to finish loading before initializing Emberline.
if not game:IsLoaded() then
	game.Loaded:Wait()
end

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

-- ========== THINGS YOU CAN EDIT ==========
-- Upload the pictures from the "backgrounds" folder to Roblox, then put each ID between the quotes.
-- Leave a theme empty and Emberline draws its own cracks instead.
local BACKGROUNDS = {
	Ember = "", -- like "rbxassetid://123456789"
	Crimson = "",
	Ocean = "",
	Forest = "",
	Violet = "",
	Mono = "",
}
local DISCORD_LINK = "" -- your own invite link
local DEFAULT_CONFIG = "" -- paste a code from Export Config here to keep your settings for good
-- =========================================

-- Runs in a published Roblox experience as a normal client LocalScript.
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local HttpService = game:GetService("HttpService")

-- This edition is intended to run as a LocalScript, not through loadstring/HttpGet.
local me = Players.LocalPlayer
while not me do
	task.wait()
	me = Players.LocalPlayer
end

local playerGui = me:WaitForChild("PlayerGui")
local gui: ScreenGui
if script.Parent and script.Parent:IsA("ScreenGui") then
	gui = script.Parent
else
	local previous = playerGui:FindFirstChild("EmberlineGui")
	if previous and previous:IsA("ScreenGui") then
		previous:Destroy()
	end
	gui = Instance.new("ScreenGui")
	gui.Name = "EmberlineGui"
	gui.ResetOnSpawn = false
	gui.Parent = playerGui
end
gui.IgnoreGuiInset = true
gui.ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets
gui.DisplayOrder = 100
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

local touchOnly = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled
local F: { [string]: any } = {} -- feature functions (one table, because Luau allows 200 variables)
local startedAt = os.clock()
local alive = true
local conns: { RBXScriptConnection } = {}
local function on(signal: any, fn: any)
	local c = signal:Connect(fn)
	table.insert(conns, c)
	return c
end

-- ---------- artwork data ----------
local ICONS: { [string]: string } = {
	["user-round"] = "17,8 16.6,9.9 15.6,11.5 13.8,12.7 11.9,13 10,12.6 8.4,11.5 7.4,9.9 7,8 7.4,6.1 8.4,4.5 10.2,3.3 12.1,3 14,3.4 15.6,4.5 16.6,6.1 17,8;20,21 19.4,17.9 17.6,15.3 14.9,13.6 12,13 9.1,13.6 6.4,15.3 4.6,17.9 4,21",
	["map-pin"] = "20,10 19.4,12.9 17.8,16.1 14.6,19.9 12,22 9.3,19.8 6.2,16.1 4.6,12.9 4,10 4.6,7.1 6.3,4.4 8.9,2.6 12,2 14.9,2.6 17.6,4.3 19.4,6.9 20,10;15,10 14.8,11.2 14,12.2 12,13 10,12.2 9.2,11.2 9,10 9.8,8 10.8,7.2 12,7 14,7.8 14.8,8.8 15,10",
	["eye"] = "2.1,12.3 2.1,11.6 3,9.8 5.5,7.2 8.5,5.6 11.8,5 15,5.4 18,6.8 20.5,9.2 22,11.9 20.7,14.6 18.3,17 15.4,18.4 12.3,19 9.1,18.6 6.1,17.2 3.7,15.1 2.1,12.3;15,12 14.2,14 13.2,14.8 12,15 10.8,14.8 9.8,14 9,12 9.8,10 10.8,9.2 12,9 14,9.8 14.8,10.8 15,12",
	["orbit"] = "20.3,6.5 21.6,9.2 22,11.9 21.6,14.9 20.4,17.4 18.5,19.6 15.9,21.2 13.2,21.9 10.3,21.9;3.7,17.5 2.4,14.8 2,11.9 2.5,8.9 3.7,6.4 5.5,4.4 8.1,2.8 11,2.1 13.7,2.2;15,12 14.2,14 13.2,14.8 12,15 10.8,14.8 9.8,14 9,12 9.8,10 10.8,9.2 12,9 14,9.8 14.8,10.8 15,12;21,5 20.4,6.4 19,7 17.6,6.5 17,5.1 17.6,3.5 19,3 20.4,3.6 21,5;7,19 6.4,20.4 5,21 3.6,20.5 3,18.9 3.6,17.5 5,17 6.4,17.6 7,19",
	["shield-check"] = "20,13 19.2,16.7 16.8,19.6 14.8,20.9 12.3,22 9.6,21.1 6.3,18.9 4.5,16 4,13.3 4.1,5.5 4.7,5 8.2,4.2 11.9,2 16.1,4.3 19.4,5.1 20,6 20,13;9,12 11,14 15,10",
	["settings"] = "9.7,4.1 10,3.2 10.8,2.3 12.7,2.1 14,3.1 14.6,5 15.4,5.9 16.7,6.3 18.4,5.9 19.4,6 20.4,6.6 20.9,7.9 20.7,9.3 19.4,10.7 19,11.8 19.3,13.2 20.9,15.2 20.6,17.1 19.1,18.1 16.6,17.7 15.5,18.1 14.6,18.9 13.8,21.1 12.3,22 11.3,21.9 10.3,21.2 9.4,19 8.6,18.1 7.3,17.7 5.6,18.1 4.6,18 3.6,17.4 3.1,16.1 3.3,14.8 4.6,13.3 5,12.2 4.7,10.8 3.2,9 3.3,7.1 4.9,5.9 7.2,6.3 8.4,6 9.3,5.3 9.7,4.1;15,12 14.2,14 13.2,14.8 12,15 10.8,14.8 9.8,14 9,12 9.8,10 10.8,9.2 12,9 14,9.8 14.8,10.8 15,12",
	["bell"] = "10.3,21 11,21.7 11.9,22 13,21.7 13.7,21;3.3,15.3 3,16.3 3.9,17 20,17 20.7,16.7 21,16.1 18.6,12.1 17.9,6.8 17.1,4.8 14.9,2.7 12.2,2 9.3,2.6 7,4.7 6.1,6.7 5.4,12 4.7,13.7 3.3,15.3",
	["globe"] = "22,12 21.2,15.9 19.1,19.1 15.9,21.2 12,22 8.1,21.2 5,19.1 2.8,16 2,12.1 2.8,8.2 5,4.9 8.1,2.8 12,2 15.9,2.8 19.1,4.9 21.2,8.1 22,12;12,2 10.3,4.2 9.1,6.5 8.3,9.2 8,12 8.3,14.7 9,17.4 10.2,19.7 11.9,21.9 13.6,20.1 15,17.4 15.7,14.7 16,12 15.7,9.2 14.9,6.5 13.7,4.2 12,2;2,12 22,12",
	["languages"] = "5,8 11,14;4,14 10,8 12,5;2,5 14,5;7,2 8,2;22,22 17,12 12,22;14,18 20,18",
	["search"] = "21,21 16.7,16.7;19,11 18.4,14.1 16.7,16.6 14.2,18.3 11.1,19 8,18.4 5.3,16.6 3.6,14.1 3,11 3.6,7.9 5.3,5.4 8,3.6 11.1,3 14.2,3.7 16.7,5.4 18.4,7.9 19,11",
	["minus"] = "5,12 19,12",
	["x"] = "18,6 6,18;6,6 18,18",
	["panel-left"] = "5,3 19.2,3 20.5,3.7 21,4.9 21,18.9 20.3,20.5 19.1,21 4.9,21 3.5,20.4 3,19.2 3,4.8 3.6,3.6 5,3;9,3 9,21",
	["pin"] = "12,17 12,22;9,10.8 8.4,12.2 5.3,14.3 5,16 5.5,16.8 18,17 18.7,16.7 19,15.4 18.7,14.2 15.7,12.3 15,10.9 15,6.7 15.5,6.1 16.9,5.8 17.7,5 18,3.6 17.4,2.6 16.2,2 8,2 6.5,2.6 6,3.7 6.3,5 7.2,5.8 8.5,6.1 9,6.8 9,10.8",
	["chevron-down"] = "6,9 11.9,14.9 18,9",
	["plane"] = "17.8,19.2 16,11 20.4,6.4 21.1,4.5 21,3 19.4,2.9 17.6,3.6 12.9,8 4.7,6.2 3.8,6.5 3.3,7.6 3.5,8.3 9,12 7,15 4,15 3,16 6,18 8,21 9,19.9 9,17.1 11.9,15 15.8,20.5 17.3,20.4 17.8,19.2",
	["ghost"] = "15,10 15,11;7.5,20.5 8.4,20 9.2,20.1 11.2,21.8 11.9,22 12.9,21.8 14.3,20.4 15.2,20 16.2,20.2 18.3,22 19.3,21.9 19.9,21.1 20,9.9 19.7,7.9 18.1,4.8 15.2,2.7 12.3,2 9.2,2.5 6.5,4.2 4.7,6.8 4,9.7 4,20.9 4.6,21.7 5.5,22 6.2,21.7 7.5,20.5;9,10 9,11",
	["rotate-cw"] = "21,12 20.3,15.5 18.3,18.4 15.3,20.4 12,21 8.5,20.3 5.5,18.3 3.6,15.3 3,11.9 3.5,9 4.9,6.4 7.3,4.3 10.1,3.2 13.1,3.1 15.9,3.9 18.1,5.2 21,8;21,3 21,8 16,8",
	["users"] = "14,22 13.9,20.4 13.4,19.2 12.3,18.3 11,18 3.9,18.2 2.3,19.7 2,22;22,16 21.8,13.8 20.5,12.4 19.2,12 15,12;19,5 18.8,6.2 18,7.2 16,8 14.8,7.8 13.8,7 13,5 13.2,3.8 14,2.8 16,2 18,2.8 18.8,3.8 19,5;11,11 10.2,13 9.2,13.8 8,14 6,13.2 5.2,12.2 5,11 5.8,9 6.8,8.2 8,8 10,8.8 10.8,9.8 11,11",
	["wifi"] = "12,20 12,20;2,8.8 4.2,7.2 6.6,6 9.2,5.3 12,5 14.8,5.3 17.4,6 19.8,7.2 22,8.8;5,12.9 8.1,10.8 12,10 15.9,10.8 19,12.9;8.5,16.4 10,15.4 11.9,15 13.8,15.4 15.5,16.4",
	["clock"] = "22,12 21.2,15.9 19.1,19.1 15.9,21.2 12,22 8.1,21.2 5,19.1 2.8,16 2,12.1 2.8,8.2 5,4.9 8.1,2.8 12,2 15.9,2.8 19.1,4.9 21.2,8.1 22,12;12,6 12,11.9 16,14",
	["check"] = "20,6 9.1,16.9 4,12",
	["save"] = "15.2,3 16.5,3.5 20.4,7.4 20.9,8.3 21,19.1 20.7,20 20,20.7 19.1,21 4.9,21 3.9,20.7 3.3,20 3,19 3,5 3.3,3.9 4.8,3 15.2,3;17,21 16.9,13.6 16.2,13 13.4,13 8,13 7.2,13.4 7,21;7,3 7,7.2 7.4,7.8 15,8",
	["trash-2"] = "10,11 10,17;14,11 14,17;19,6 19,20.2 18.3,21.5 17,22 6.8,22 5.4,21.3 5,20 5,6;3,6 21,6;8,6 8.2,3.1 9.1,2.2 10,2 14.2,2 15.1,2.3 16,3.6 16,6",
	["arrow-up"] = "5,12 11.9,5.1 19,12;12,19 12,5",
	["arrow-down"] = "12,5 12,19;19,12 12.1,18.9 5,12",
}
local ART = {
	LOGO = "3,2,8,51.8;5,2,8,51;7,1,8,50.5;8,2,8,50;10,1,8,49.5;11,2,8,49;13,1,8,48.5;14,1,8,48;15,10,8,22;25,1,8,40.5;26,1,8,39.8;27,1,8,39.3;28,1,8,38.5;29,1,8,38;30,1,8,22.8;30,1,25.8,37.5;30,1,45.5,48.8;31,1,8,22.3;31,1,30,36.8;31,1,44.8,48.5;32,1,8,21.8;32,1,34.5,36.3;32,1,44.3,48;33,1,8,21.3;33,1,43.8,47.8;34,2,8,20.8;34,1,43,47.5;35,1,27.8,30.8;35,1,42.5,47;36,1,8,20;36,1,27.3,35;36,1,41.8,46.8;37,1,8,19.5;37,1,26.8,39.3;37,1,41.3,46.5;38,1,8,19;38,1,26.3,46;39,1,8,18.5;39,2,25.8,45.8;40,2,8,18;41,1,25,45;42,1,8,17.3;42,1,24.5,27;43,1,8,13.3;43,1,24,27;44,1,23.5,27;45,2,23,27;47,1,22.3,27;48,1,18.3,27;49,2,13,27;51,2,13,54.8;53,2,13,54;55,1,13,53.5;56,2,13,53;58,1,13,52.5;59,2,13,52;61,1,13,51.5;62,1,13,51",
	CRACKS = "615,506,592,478,2;592,478,578,445,2;578,445,592,426,0;592,426,604,407,0;604,407,640,426,1;640,426,679,439,1;679,439,679,457,10;679,457,676,474,10;676,474,658,499,14;658,499,636,501,14;636,501,615,506,14;912,181,911,211,21;911,211,902,239,21;902,239,882,247,15;882,247,861,251,15;861,251,847,246,7;847,246,858,214,4;858,214,872,182,4;872,182,890,179,6;890,179,907,177,6;907,177,912,181,11;995,383,1019,390,28;1019,390,1031,392,28;1031,473,1003,465,3;1003,465,972,458,3;972,458,980,419,23;980,419,995,383,23;912,181,944,192,21;944,192,945,206,39;945,206,938,229,52;938,229,926,250,52;926,250,902,239,39;373,391,409,400,0;409,400,443,415,0;443,415,454,441,0;454,441,468,466,0;468,466,448,513,0;448,513,424,557,0;424,557,399,576,0;399,576,372,575,0;372,575,313,540,0;313,540,267,489,0;267,489,276,465,0;276,465,279,440,0;279,440,324,413,0;324,413,373,391,0;242,274,238,319,0;238,319,222,362,0;310,1,318,15,0;318,15,281,57,0;281,57,248,103,0;905,647,915,633,0;915,633,949,647,0;373,391,353,342,0;353,342,347,290,0;347,290,388,253,0;388,253,428,216,0;428,216,467,261,0;467,261,508,305,0;508,305,470,357,0;470,357,443,415,0;248,103,266,128,0;266,128,281,156,0;281,156,269,215,0;269,215,247,271,0;247,271,242,274,0;204,609,240,641,0;240,641,249,647,0;1031,93,1019,85,27;1019,85,1023,78,8;1023,78,1031,76,5;347,290,296,285,0;296,285,247,271,0;281,156,354,174,0;354,174,428,172,0;428,172,427,194,0;427,194,428,216,0;471,466,526,460,0;526,460,578,445,0;615,506,607,533,13;607,533,592,552,15;592,552,568,553,9;568,553,516,513,0;516,513,471,466,0;949,1,941,11,0;941,11,894,66,0;894,66,865,64,0;865,64,844,48,0;844,48,825,31,0;825,31,827,1,0;603,257,602,200,0;602,200,588,145,0;588,145,608,122,0;608,122,630,100,0;630,100,659,93,0;659,93,688,93,0;688,93,713,126,0;713,126,735,162,0;735,162,712,208,0;712,208,697,258,0;697,258,650,252,0;650,252,603,257,0;864,412,858,433,99;855,434,838,425,86;838,425,821,415,86;821,415,821,391,62;821,391,845,384,69;845,384,855,398,92;855,398,864,412,92;298,647,323,619,0;323,619,372,575,0;399,576,421,647,0;588,145,514,147,0;514,147,441,150,0;441,150,435,100,0;435,100,427,50,0;427,50,444,30,0;444,30,505,24,0;505,24,566,15,0;566,15,592,62,0;592,62,630,100,0;532,647,537,637,3;537,637,568,634,13;568,634,584,644,38;584,644,588,647,38;786,475,764,470,93;764,470,761,439,73;761,439,790,425,59;793,427,798,440,72;798,440,793,458,90;793,458,786,475,90;679,618,683,609,100;683,609,693,605,100;693,605,722,623,73;722,623,752,641,73;752,641,749,647,35;691,647,678,633,89;678,633,679,618,100;424,557,470,580,0;470,580,518,599,0;518,599,528,617,4;528,617,537,637,4;508,305,538,306,0;538,306,567,303,0;567,303,589,332,0;589,332,606,364,0;606,364,603,385,0;603,385,604,407,0;1019,85,1010,93,10;1010,93,988,105,12;988,105,980,107,11;980,107,951,97,3;951,97,921,92,3;921,92,906,81,0;906,81,894,66,0;997,1,1001,16,0;1001,16,1023,78,0;966,305,969,303,100;969,303,993,307,90;993,307,1014,317,90;1014,317,1014,331,64;1014,331,999,350,69;999,350,984,368,69;984,368,971,354,88;971,354,959,339,88;959,339,961,321,100;961,321,966,305,100;843,609,844,582,21;844,582,850,556,21;850,556,861,548,25;861,548,890,561,10;890,561,919,574,10;919,574,914,601,1;914,601,913,629,1;913,629,879,618,3;879,618,843,609,3;786,475,797,487,100;797,487,797,514,97;797,514,789,529,94;789,529,764,531,99;764,531,756,505,90;756,505,741,482,90;741,482,764,470,77;945,546,933,561,4;933,561,919,574,4;861,548,860,528,40;860,528,864,509,40;864,509,882,498,58;882,498,911,506,33;911,506,938,519,33;938,519,945,546,9;786,367,771,373,15;767,372,743,333,2;743,333,724,291,2;724,291,765,279,2;765,279,808,278,2;808,278,818,303,12;818,303,811,324,25;811,324,806,345,25;806,345,786,367,23;279,440,248,402,0;248,402,222,362,0;443,1,444,30,0;427,50,374,28,0;374,28,318,15,0;1031,270,1030,269,66;1030,269,1031,262,90;709,1,721,46,0;721,46,704,70,0;704,70,688,93,0;566,15,571,1,0;865,64,843,104,0;843,104,829,147,0;829,147,799,159,0;799,159,769,171,0;769,171,752,168,0;752,168,735,162,0;721,46,772,34,0;772,34,825,31,0;441,150,428,172,0;1031,603,1024,588,0;1024,588,1009,561,0;1009,561,1026,522,0;1026,522,1031,506,0;995,383,984,369,57;1014,331,1031,341,27;767,631,768,599,57;768,599,794,587,71;794,587,816,597,38;816,597,835,613,38;835,613,824,634,15;824,634,817,647,15;800,647,791,642,23;791,642,767,631,23;915,633,913,629,0;945,546,977,551,1;977,551,1009,561,1;1031,620,1007,635,0;1007,635,996,647,0;601,585,602,580,29;602,580,635,587,62;635,587,669,591,62;669,591,683,609,99;679,618,652,620,91;652,620,625,621,91;625,621,612,604,47;612,604,601,585,47;936,440,913,444,64;913,444,892,455,64;892,455,877,442,98;877,442,858,433,98;864,412,878,402,100;878,402,892,393,100;892,393,912,418,75;912,418,936,440,75;731,555,730,570,99;730,570,709,585,99;709,585,693,605,99;669,591,664,561,87;664,561,673,544,66;673,544,686,529,66;686,529,707,533,63;707,533,731,555,86;850,556,827,550,49;827,550,804,550,49;804,550,789,529,85;797,514,829,513,75;829,513,861,507,75;679,439,696,432,12;696,432,711,421,12;711,421,722,453,38;722,453,738,482,38;738,482,721,491,60;721,491,699,479,29;699,479,676,474,29;603,257,588,282,0;588,282,567,303,0;843,609,835,613,16;794,587,800,569,69;800,569,804,550,69;592,552,602,580,20;601,585,582,608,26;582,608,568,634,26;518,599,541,574,3;541,574,568,553,3;658,499,672,514,34;672,514,686,529,34;664,561,634,549,41;634,549,607,533,41;613,647,614,646,64;614,646,618,647,92;767,631,752,641,41;730,570,747,587,93;747,587,768,599,93;917,366,897,371,99;895,369,891,349,95;891,349,886,329,95;886,329,909,317,79;909,317,916,319,82;916,319,930,345,95;930,345,917,366,100;724,291,720,290,0;720,290,707,275,0;707,275,697,258,0;769,171,793,214,0;793,214,820,254,0;820,254,808,278,5;771,373,782,398,31;782,398,790,425,31;761,439,737,430,33;737,430,715,415,33;715,415,718,403,13;718,403,740,384,12;740,384,767,372,12;936,440,964,459,28;964,459,954,490,18;954,490,938,519,18;882,498,886,476,76;886,476,892,455,76;909,317,904,300,60;904,300,896,285,60;896,285,911,275,51;911,275,929,271,51;929,271,943,296,78;943,296,931,309,81;931,309,916,319,81;267,489,239,504,0;731,555,748,544,98;748,544,764,531,98;720,290,700,322,0;700,322,679,354,0;679,354,643,360,0;643,360,606,364,0;963,183,944,192,37;907,177,918,136,3;918,136,921,92,3;980,107,976,141,22;976,141,970,175,22;970,175,963,183,40;963,183,983,206,74;983,206,1007,224,74;1007,224,996,236,98;996,236,965,233,91;965,233,945,206,63;1017,164,1007,176,69;1007,176,988,177,55;988,177,970,175,55;988,105,1000,135,34;1000,135,1017,164,34;721,491,711,511,58;711,511,707,533,58;711,421,715,415,15;926,250,931,260,58;931,260,929,271,64;896,285,886,282,38;886,282,872,267,18;872,267,861,251,18;892,393,897,371,98;917,366,930,378,88;930,378,945,389,88;945,389,942,415,48;942,415,936,440,48;969,303,981,272,100;981,272,992,265,100;992,265,1011,276,95;1011,276,1015,296,77;1015,296,1015,316,77;668,647,678,633,100;953,255,981,272,95;966,305,943,296,96;931,260,953,255,74;797,487,815,477,100;815,477,833,469,100;833,469,847,488,86;847,488,861,507,86;679,354,701,377,3;701,377,718,403,3;1007,176,1018,197,92;1018,197,1028,218,92;1028,218,1007,224,99;847,246,820,254,5;829,147,849,166,1;849,166,872,182,1;1031,219,1028,218,99;1017,164,1031,164,78;930,345,959,339,100;984,369,965,380,69;965,380,945,389,69;886,329,865,321,69;865,321,877,302,46;877,302,886,282,46;855,434,836,457,99;836,457,816,450,93;816,450,798,440,93;793,427,821,415,65;845,384,850,366,80;850,366,856,362,82;856,362,876,364,97;876,364,895,369,97;964,459,972,458,14;786,367,804,379,36;804,379,821,391,36;806,345,827,358,52;827,358,850,366,52;865,321,858,322,57;858,322,839,311,35;839,311,818,303,35;625,621,614,646,69;1011,276,1030,269,83;1031,311,1015,316,56;858,322,858,342,73;858,342,856,362,73;1031,135,1028,128,41;1028,128,1010,93,41;836,457,833,469,100;996,236,992,265,100;953,255,965,233,84",
	FAULT = "1050,196;985,262;958,330;886,372;862,446;790,486;752,560;690,592;655,665",
}

local THEMES = {
	Ember = { "b8512e", "7c3621", "1a0908", "ff7239", "ffb698" },
	Crimson = { "a52a3c", "641b28", "150609", "ff4d5e", "ffb3ba" },
	Ocean = { "22688f", "173f5c", "050d15", "3fb4f2", "b5e2fb" },
	Forest = { "3b7a45", "234a2b", "07100a", "5fd07a", "c3f0cd" },
	Violet = { "68489f", "3e2b63", "0c0815", "a883ff", "dccfff" },
	Mono = { "5d5d62", "38383c", "0c0c0d", "f0f0f0", "e4e4e7" },
}
local THEME_NAMES = { "Ember", "Crimson", "Ocean", "Forest", "Violet", "Mono" }
local SWATCHES = { "ef4444", "f97316", "facc15", "22c55e", "06b6d4", "3b82f6", "a855f7", "ec4899" }
local FONTS = {
	Clean = "rbxassetid://12187365364", -- Inter
	Builder = "rbxasset://fonts/families/BuilderSans.json",
	Rounded = "rbxasset://fonts/families/Nunito.json",
	Code = "rbxasset://fonts/families/RobotoMono.json",
}
local WHITE = Color3.fromRGB(255, 250, 247)
local BLACK = Color3.new(0, 0, 0)

-- Spanish | Portuguese | French | German. Anything not listed stays in English.
local LANGS = { Spanish = 1, Portuguese = 2, French = 3, German = 4 }
local WORDS: { [string]: { string } } = {}
for line in ([[
Player=Jugador|Jogador|Joueur|Spieler
Teleport=Teletransporte|Teleporte|Téléport|Teleport
Visuals=Visuales|Visuais|Visuels|Ansicht
Troll=Troll|Troll|Troll|Troll
AC Tests=Pruebas AC|Testes AC|Tests AC|AC-Tests
Settings=Ajustes|Ajustes|Réglages|Optionen
Icons Only=Solo iconos|Só ícones|Icônes|Nur Symbole
Movement=Movimiento|Movimento|Mouvement|Bewegung
Flight=Vuelo|Voo|Vol|Flug
WalkSpeed=Velocidad|Velocidade|Vitesse|Tempo
Jump Power=Salto|Pulo|Saut|Sprungkraft
Gravity=Gravedad|Gravidade|Gravité|Schwerkraft
Infinite Jump=Salto infinito|Pulo infinito|Saut infini|Endlos springen
Fly=Volar|Voar|Voler|Fliegen
Fly Speed=Velocidad de vuelo|Velocidade de voo|Vitesse de vol|Flugtempo
No-Clip=Atravesar|Atravessar|Traverser|Durch Wände
Save Position=Guardar posición|Salvar posição|Enregistrer|Position sichern
Saved Positions=Posiciones|Posições|Positions|Positionen
Go To Position=Ir a la posición|Ir à posição|Y aller|Hingehen
Delete Position=Borrar posición|Apagar posição|Supprimer|Löschen
Tap To Teleport=Tocar y viajar|Tocar e ir|Toucher et aller|Tippen und los
Go To Player=Ir al jugador|Ir ao jogador|Aller au joueur|Zum Spieler
Travel Method=Modo de viaje|Modo de viagem|Mode de trajet|Reiseart
Tween Speed=Velocidad tween|Velocidade tween|Vitesse tween|Tween-Tempo
Player Highlights=Resaltar jugadores|Destacar jogadores|Contours|Umrisse
Name Labels=Nombres|Nomes|Noms|Namen
Distance Labels=Distancias|Distâncias|Distances|Abstände
Full Bright=Luz total|Luz total|Pleine lumière|Volles Licht
Field of View=Campo de visión|Campo de visão|Champ de vision|Sichtfeld
Orbit Parts=Orbitar piezas|Orbitar peças|Orbite d'objets|Teile kreisen
Spin=Girar|Girar|Tourner|Drehen
Spin Speed=Velocidad de giro|Velocidade de giro|Vitesse|Drehtempo
Orbit Player=Orbitar jugador|Orbitar jogador|Orbiter joueur|Spieler umkreisen
Float=Flotar|Flutuar|Flotter|Schweben
Big Head=Cabeza grande|Cabeça grande|Grosse tête|Großer Kopf
Run All Tests=Probar todo|Testar tudo|Tout tester|Alle testen
Clear Results=Borrar resultados|Limpar|Effacer|Löschen
Theme=Tema|Tema|Thème|Thema
Language=Idioma|Idioma|Langue|Sprache
Menu Size=Tamaño del menú|Tamanho do menu|Taille du menu|Menügröße
Reset All=Restablecer todo|Redefinir tudo|Tout réinitialiser|Alles zurücksetzen
Unload Menu=Cerrar menú|Fechar menu|Fermer le menu|Menü beenden]]):gmatch("[^\n]+") do
	local key, rest = line:match("^(.-)=(.+)$")
	if key then
		WORDS[key] = rest:split("|")
	end
end

-- ---------- theme, fonts, corners: everything registers once and is repainted together ----------
local P: { [string]: Color3 } = {}
local painted: { [Instance]: { [string]: string } } = {}
local texts: { [any]: { size: number, bold: boolean? } } = {}
local words: { [any]: string } = {}
local corners: { [UICorner]: number } = {}
local V: { [string]: any } = {} -- current value of every control
local fps = 60

local function buildPalette()
	local t = THEMES[V.theme or "Ember"] or THEMES.Ember
	P.hi, P.mid, P.lo = Color3.fromHex(t[1]), Color3.fromHex(t[2]), Color3.fromHex(t[3])
	P.ac, P.pale = Color3.fromHex(t[4]), Color3.fromHex(t[5])
	if V.customAccent then
		P.ac = Color3.fromHex(SWATCHES[V.accentIndex or 1])
		P.pale = P.ac:Lerp(WHITE, 0.6)
	end
	P.nav = P.lo:Lerp(BLACK, 0.45)
	P.row = P.lo:Lerp(P.mid, 0.48)
	P.box = P.lo:Lerp(P.mid, 0.14)
	P.edge = P.lo:Lerp(P.ac, 0.36)
	P.sel = P.lo:Lerp(P.ac, 0.34)
	P.track = P.lo:Lerp(BLACK, 0.25)
	P.sub = P.pale:Lerp(Color3.fromRGB(205, 190, 185), 0.6)
	P.dim = P.sub:Lerp(P.lo, 0.12)
	P.white = WHITE
	P.ink = P.lo
end
buildPalette()

-- Destroy something and drop it from the lists above.
local function wipe(inst: any)
	for _, d in inst:GetDescendants() do
		painted[d], texts[d], words[d], corners[d] = nil, nil, nil, nil
	end
	painted[inst], texts[inst], words[inst], corners[inst] = nil, nil, nil, nil
	inst:Destroy()
end
local function wipeChildren(inst: any)
	for _, d in inst:GetChildren() do
		wipe(d)
	end
end
local function paint(inst: any, prop: string, role: string)
	painted[inst] = painted[inst] or {}
	painted[inst][prop] = role
	inst[prop] = P[role]
end
local function repaint()
	buildPalette()
	for inst, props in painted do
		for prop, role in props do
			(inst :: any)[prop] = P[role]
		end
	end
end

local function new(class: string, props: { [string]: any }, parent: any): any
	local inst: any = Instance.new(class)
	if inst:IsA("GuiObject") then
		inst.BorderSizePixel = 0
		if class ~= "Frame" and class ~= "ScrollingFrame" then
			inst.BackgroundTransparency = 1
		end
	end
	for k, v in props do
		inst[k] = v
	end
	inst.Parent = parent
	return inst
end
local function rect(x: number, y: number, w: number, h: number)
	return { Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, h) }
end
local function frame(parent: any, x: number, y: number, w: number, h: number, role: string?, alpha: number?): any
	local f = new("Frame", rect(x, y, w, h), parent)
	if role then
		paint(f, "BackgroundColor3", role)
		f.BackgroundTransparency = alpha or 0
	else
		f.BackgroundTransparency = 1
	end
	return f
end
local function round(inst: any, base: number)
	local c = new("UICorner", { CornerRadius = UDim.new(0, base) }, inst)
	corners[c] = base
	return c
end
local function circle(inst: any)
	new("UICorner", { CornerRadius = UDim.new(1, 0) }, inst)
end
local function stroke(inst: any, role: string, thickness: number, alpha: number?): any
	local s = new("UIStroke", {
		Thickness = thickness,
		Transparency = alpha or 0,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
	}, inst)
	paint(s, "Color", role)
	return s
end
local function fontOf(bold: boolean?): Font
	return Font.new(FONTS[V.font or "Clean"] or FONTS.Clean, bold and Enum.FontWeight.SemiBold or Enum.FontWeight.Regular)
end
local function translate(s: string): string
	local lang = V.translate and V.language or "English"
	if lang == "Auto (Roblox)" then
		local code = game:GetService("LocalizationService").RobloxLocaleId:sub(1, 2)
		lang = ({ es = "Spanish", pt = "Portuguese", fr = "French", de = "German" })[code] or "English"
	end
	local i = LANGS[lang]
	return i and WORDS[s] and WORDS[s][i] or s
end
local function text(parent: any, s: string, x: number, y: number, w: number, h: number, size: number, role: string?, bold: boolean?, class: string?): any
	local t = new(class or "TextLabel", rect(x, y, w, h), parent)
	t.TextXAlignment = Enum.TextXAlignment.Left
	t.TextTruncate = Enum.TextTruncate.AtEnd
	t.Text = translate(s)
	texts[t] = { size = size, bold = bold }
	t.TextSize = size * (V.fontSize or 90) / 90
	t.FontFace = fontOf(bold)
	paint(t, "TextColor3", role or "white")
	words[t] = s
	return t
end
-- Keeps titles readable where they sit right on the lava.
local function outlined(t: any)
	paint(t, "TextStrokeColor3", "lo")
	t.TextStrokeTransparency = 0.2
end
local function setText(t: any, s: string)
	words[t] = nil
	t.Text = s
end

-- ---------- drawing without images ----------
-- One straight line as a thin rotated frame, in design units.
local function line(parent: any, x1: number, y1: number, x2: number, y2: number, w: number, role: string, alpha: number?): any
	local len = math.sqrt((x2 - x1) ^ 2 + (y2 - y1) ^ 2)
	local f = new("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromOffset((x1 + x2) / 2, (y1 + y2) / 2),
		Size = UDim2.fromOffset(len + w * 0.7, w),
		Rotation = math.deg(math.atan2(y2 - y1, x2 - x1)),
		BackgroundTransparency = alpha or 0,
	}, parent)
	paint(f, "BackgroundColor3", role)
	return f
end
local function icon(parent: any, name: string, x: number, y: number, size: number, role: string?): any
	local f = frame(parent, x, y, size, size)
	local k = size / 24
	for _, path in (ICONS[name] or ""):split(";") do
		local px, py
		for sx, sy in path:gmatch("(%-?[%d%.]+),(%-?[%d%.]+)") do
			local cx, cy = tonumber(sx) :: number * k, tonumber(sy) :: number * k
			if px then
				line(f, px, py, cx, cy, 1.9 * k, role or "white")
			end
			px, py = cx, cy
		end
	end
	return f
end
local function paintIcon(f: any, role: string)
	for _, l in f:GetChildren() do
		paint(l, "BackgroundColor3", role)
	end
end
local function logo(parent: any, x: number, y: number, size: number): any
	local f = frame(parent, x, y, size, size * 66 / 62)
	local k = size / 62
	for y0, h, x1, x2 in ART.LOGO:gmatch("([%d%.]+),([%d%.]+),([%d%.]+),([%d%.]+)") do
		local a, b = tonumber(x1) :: number * k, tonumber(x2) :: number * k
		frame(f, a, tonumber(y0) :: number * k, b - a, tonumber(h) :: number * k + 0.4, "ac")
	end
	return f
end

local function tween(inst: any, time: number, props: { [string]: any })
	if V.animations == false then
		for k, v in props do
			inst[k] = v
		end
		return nil
	end
	local t = TweenService:Create(inst, TweenInfo.new(time, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), props)
	t:Play()
	return t
end

-- ---------- window ----------
local ambience = frame(gui, 0, 0, 0, 0)
ambience.Size = UDim2.fromScale(1, 1)
ambience.ClipsDescendants = true
local hud = frame(gui, 0, 0, 0, 0)
hud.Size = UDim2.fromScale(1, 1)
hud.ZIndex = 2

local win = new("Frame", {
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.fromOffset(1040, 656),
	BackgroundColor3 = WHITE,
	Active = true,
	ZIndex = 3,
}, gui)
local winScale = new("UIScale", {}, win)
round(win, 9)
local outlineGradient = new("UIGradient", {
	Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromHex("ff5f57")),
		ColorSequenceKeypoint.new(0.18, Color3.fromHex("ffd84d")),
		ColorSequenceKeypoint.new(0.36, Color3.fromHex("58d968")),
		ColorSequenceKeypoint.new(0.52, Color3.fromHex("53e3f0")),
		ColorSequenceKeypoint.new(0.68, Color3.fromHex("6a6cf5")),
		ColorSequenceKeypoint.new(0.86, Color3.fromHex("e15be0")),
		ColorSequenceKeypoint.new(1, Color3.fromHex("ff5f6b")),
	}),
}, win)
local inner = frame(win, 4, 4, 1032, 648, "lo")
inner.ClipsDescendants = true
round(inner, 6)

local lava = frame(inner, 0, 0, 1032, 648)
local lavaTint = frame(lava, 0, 0, 1032, 648, "hi", 0)
new("UIGradient", {
	Rotation = 145,
	Color = ColorSequence.new(Color3.new(0.12, 0.12, 0.12), Color3.new(0.75, 0.75, 0.75)),
}, lavaTint)
local lavaImage = new("ImageLabel", rect(0, 0, 1032, 648), lava)
local lavaLines = frame(lava, 0, 0, 1032, 648)
local pulses: { any } = {} -- the bright middle of the crack
do
	for a, b, c, d, w in ART.CRACKS:gmatch("(%-?%d+),(%-?%d+),(%-?%d+),(%-?%d+),(%d+)") do
		local heat = tonumber(w) :: number / 100
		line(lavaLines, tonumber(a) :: number, tonumber(b) :: number, tonumber(c) :: number, tonumber(d) :: number,
			1 + heat * 9, heat > 0.5 and "ac" or "edge", 0.45 - heat * 0.35)
	end
	local px, py
	for a, b in ART.FAULT:gmatch("(%d+),(%d+)") do
		local x, y = math.min(tonumber(a) :: number, 1028), math.min(tonumber(b) :: number, 644)
		if px then
			for i, w in { 26, 13, 4 } do
				local l = line(lavaLines, px, py, x, y, w, i == 3 and "pale" or "ac", ({ 0.75, 0.35, 0 })[i])
				table.insert(pulses, { l, ({ 0.75, 0.35, 0 })[i], #pulses })
			end
		end
		px, py = x, y
	end
end
local customImage = new("ImageLabel", rect(0, 0, 1032, 648), inner)
customImage.ScaleType = Enum.ScaleType.Crop
customImage.Visible = false
local sparks: { any } = {}
for i = 1, 18 do
	local s = frame(inner, 0, 0, 3, 3, i % 3 == 0 and "ac" or "pale")
	circle(s)
	table.insert(sparks, { f = s, x = 600 + math.random() * 420, y = math.random() * 648, v = 14 + math.random() * 30 })
end

local header = frame(inner, 0, 0, 1032, 96)
header.Active = true
logo(header, 26, 22, 48)
local title = text(header, "Emberline", 88, 22, 150, 34, 27, "white", true)
words[title] = nil
text(header, "TEST PANEL", 89, 54, 120, 16, 11, "pale", true)
do
	local ver = text(header, "v1.0", 236, 30, 62, 34, 13, "white", true)
	ver.TextXAlignment = Enum.TextXAlignment.Center
	stroke(ver, "edge", 1.5)
	round(ver, 3)
end

local popover: any = nil
local function closePopover()
	if popover then
		wipe(popover)
		popover = nil
	end
end

local clickSound = new("Sound", { SoundId = "rbxasset://sounds/clickfast.wav", Volume = 0.4 }, gui)
local function button(parent: any, x: number, y: number, w: number, h: number, fn: () -> ()): any
	local b = new("TextButton", rect(x, y, w, h), parent)
	b.Text = ""
	b.AutoButtonColor = false
	b.Activated:Connect(function()
		if V.clickSounds then
			clickSound:Play()
		end
		fn()
	end)
	return b
end

-- Drag anything. `allowed` can veto it.
local function draggable(handle: any, target: any, allowed: (() -> boolean)?)
	local moved = false
	handle.InputBegan:Connect(function(input: InputObject)
		if input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch then
			return
		end
		moved = false
		if allowed and not allowed() then
			return
		end
		local from, start = input.Position, target.Position
		local move, stop
		move = UserInputService.InputChanged:Connect(function(i: InputObject)
			if i == input or (input.UserInputType == Enum.UserInputType.MouseButton1 and i.UserInputType == Enum.UserInputType.MouseMovement) then
				local d = i.Position - from
				if moved or d.Magnitude > 8 then
					moved = true
					target.Position = UDim2.new(start.X.Scale, start.X.Offset + d.X, start.Y.Scale, start.Y.Offset + d.Y)
				end
			end
		end)
		stop = UserInputService.InputEnded:Connect(function(i: InputObject)
			if i == input or i.UserInputType == input.UserInputType then
				move:Disconnect()
				stop:Disconnect()
			end
		end)
	end)
	return function()
		return moved
	end
end
draggable(header, win)

-- ---------- popups ----------
local history: { { string } } = {}
local popupList = frame(gui, 0, 0, 400, 600)
popupList.ZIndex = 8
local popupScale = new("UIScale", {}, popupList)
local popupLayout = new("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }, popupList)
local function notify(head: string, body: string?)
	table.insert(history, 1, { head, body or "" })
	history[21] = nil
	local f = frame(popupList, 0, 0, 400, 76, "box", 0.05)
	round(f, 4)
	stroke(f, "ac", 1.5, 0.3)
	text(f, head, 18, body and 14 or 26, 364, 24, 17, "white", true)
	if body then
		text(f, body, 18, 40, 364, 20, 13, "sub")
	end
	task.delay(({ Short = 1.5, Normal = 3.5, Long = 7 })[V.popupTime or "Normal"] or 3.5, function()
		wipe(f)
	end)
end

local function dialog(head: string, body: string, code: string?, yes: string?, fn: (() -> ())?)
	closePopover()
	local shade = new("TextButton", rect(0, 0, 1032, 648), inner)
	shade.BackgroundTransparency = 0.3
	shade.BackgroundColor3 = P.track
	shade.AutoButtonColor = false
	shade.Text = ""
	shade.ZIndex = 20
	popover = shade
	local h = code and 330 or 250
	local box = frame(shade, 266, (648 - h) / 2, 500, h, "box")
	round(box, 4)
	stroke(box, "ac", 1.5)
	text(box, head, 24, 20, 452, 28, 21, "white", true)
	local t = text(box, body, 24, 56, 452, code and 60 or 110, 15, "sub")
	t.TextWrapped = true
	t.TextYAlignment = Enum.TextYAlignment.Top
	if code then
		local c = text(box, code, 24, 124, 452, 124, 14, "white", false, "TextBox")
		words[c] = nil
		c.Text = code
		c.BackgroundTransparency = 0
		paint(c, "BackgroundColor3", "track")
		c.ClearTextOnFocus = false
		c.MultiLine = true
		c.TextWrapped = true
		c.TextYAlignment = Enum.TextYAlignment.Top
	end
	local function choice(label: string, x: number, w: number, main: boolean, act: (() -> ())?)
		local b = button(box, x, h - 74, w, 52, function()
			closePopover()
			if act then
				act()
			end
		end)
		b.BackgroundTransparency = 0
		paint(b, "BackgroundColor3", main and "ac" or "row")
		round(b, 3)
		local l = text(b, label, 0, 0, w, 52, 17, main and "ink" or "white", true)
		l.TextXAlignment = Enum.TextXAlignment.Center
	end
	if yes then
		choice("Cancel", 24, 220, false)
		choice(yes, 256, 220, true, fn)
	else
		choice("Close", 24, 452, true)
	end
end

-- items: { label, sub?, icon?, selected?, fn? }
local function menuList(head: string?, x: number, y: number, w: number, items: { any }, search: ((string) -> { any })?)
	closePopover()
	local back = new("TextButton", rect(0, 0, 1032, 648), inner)
	back.Text = ""
	back.AutoButtonColor = false
	back.ZIndex = 20
	back.Activated:Connect(closePopover)
	popover = back
	local top = (head and 42 or 12) + (search and 54 or 0)
	local box = new("TextButton", rect(x, y, w, 100), back)
	box.Text = ""
	box.AutoButtonColor = false
	box.BackgroundTransparency = 0.03
	paint(box, "BackgroundColor3", "box")
	round(box, 4)
	stroke(box, "ac", 1.5)
	if head then
		text(box, head, 16, 10, w - 32, 26, 17, "white", true)
	end
	local holder = frame(box, 12, top, w - 24, 100)
	local list = new("ScrollingFrame", { Size = UDim2.fromScale(1, 1) }, holder)
	list.BackgroundTransparency = 1
	list.ScrollBarThickness = 5
	list.ScrollingDirection = Enum.ScrollingDirection.Y
	paint(list, "ScrollBarImageColor3", "ac")
	local function fill(rows: { any })
		wipeChildren(list)
		for i, it in rows do
			local h = it.sub and 54 or 46
			local b = button(list, 0, (i - 1) * 58, w - 32, h, function()
				if it.fn then
					closePopover()
					it.fn()
				end
			end)
			b.BackgroundTransparency = it.selected and 0 or 0.4
			paint(b, "BackgroundColor3", it.selected and "sel" or "row")
			round(b, 3)
			local left = it.color and 44 or 14
			if it.color then
				local dot = frame(b, 12, 13, 20, 20)
				dot.BackgroundTransparency = 0
				dot.BackgroundColor3 = it.color
				circle(dot)
			end
			text(b, it.label, left, it.sub and 6 or 0, w - left - 44, it.sub and 24 or h, 17, "white", true)
			if it.sub then
				text(b, it.sub, left, 29, w - left - 44, 18, 13, "sub")
			end
		end
		local total = #rows * 58
		local h = math.min(total, 616 - y - top)
		holder.Size = UDim2.fromOffset(w - 24, h)
		list.CanvasSize = UDim2.fromScale(0, total / math.max(1, h))
		box.Size = UDim2.fromOffset(w, top + h + 8)
	end
	if search then
		local input = text(box, "", 16, 44, w - 32, 42, 17, "white", true, "TextBox")
		words[input] = nil
		input.PlaceholderText = "Search"
		input.ClearTextOnFocus = false
		input.BackgroundTransparency = 0
		paint(input, "BackgroundColor3", "track")
		input:GetPropertyChangedSignal("Text"):Connect(function()
			fill(search(input.Text))
		end)
	end
	fill(items)
end

-- ---------- tabs and rows ----------
local nav = frame(inner, 10, 96, 226, 543, "nav", 0.25)
round(nav, 5)
type Page = { frame: any, holder: any, name: string, sections: { any }, y: { number }, tab: any, icons: { any }, stick: any }
local pages: { [string]: Page } = {}
local order: { string } = {}
local current = ""
local controls: { [string]: any } = {}
local controlList: { any } = {}
local results: { [string]: any } = {}

local function updateScroll(p: Page)
	-- Rotated lines ignore clipping, so icons outside the page are hidden by hand.
	local h, s = p.frame.AbsoluteSize.Y, winScale.Scale
	local cy = p.frame.CanvasPosition.Y / s
	for _, it in p.icons do
		local y = it.y * s - p.frame.CanvasPosition.Y
		it.f.Visible = y > 0 and y + it.h * s < h
	end
	local any = false
	for col = 1, 2 do
		local name = ""
		for _, sec in p.sections do
			if sec.col == col and sec.y + 20 < cy and sec.bottom > cy + 50 then
				name = sec.name
			end
		end
		words[p.stick[col]] = name
		p.stick[col].Text = translate(name)
		p.stick.bar[col].Visible = name ~= ""
		any = any or name ~= ""
	end
	p.stick.frame.Visible = any and current == p.name
end

local function showTab(name: string)
	closePopover()
	current = name
	for n, p in pages do
		local sel = n == name
		p.holder.Visible = sel
		p.stick.frame.Visible = false
		local style = V.tabStyle or "Line"
		p.tab.button.BackgroundTransparency = sel and 0 or 1
		paint(p.tab.button, "BackgroundColor3", style == "Fill" and "ac" or "sel")
		p.tab.mark.Visible = sel and style == "Line"
		local role = sel and (style == "Fill" and "ink" or "white") or "dim"
		paint(p.tab.label, "TextColor3", role)
		paintIcon(p.tab.icon, role)
	end
	if pages[name] then
		updateScroll(pages[name])
	end
end

local function newPage(name: string, ic: string): Page
	local i = #order
	table.insert(order, name)
	local tab: any = {}
	tab.button = button(nav, 14, 16 + i * 66, 198, 60, function()
		showTab(name)
	end)
	round(tab.button, 3)
	tab.mark = frame(tab.button, 0, 0, 4, 60, "ac")
	tab.icon = icon(tab.button, ic, 15, 16, 28, "dim")
	tab.label = text(tab.button, name, 58, 0, 136, 60, 20, "dim", true)
	local holder = frame(inner, 252, 104, 764, 534)
	holder.Visible = false
	local f = new("ScrollingFrame", { Size = UDim2.fromScale(1, 1) }, holder)
	f.BackgroundTransparency = 1
	f.ScrollBarThickness = 8
	f.ScrollingDirection = Enum.ScrollingDirection.Y
	paint(f, "ScrollBarImageColor3", "ac")
	local bar = frame(inner, 252, 100, 736, 46, "lo", 0.02)
	bar.Visible = false
	bar.ZIndex = 4
	local under = frame(bar, 0, 44, 0, 2, "ac", 0.25)
	under.Size = UDim2.new(1, 0, 0, 2)
	local stick: any = { frame = bar, bar = {} }
	for col = 1, 2 do
		stick[col] = text(bar, "", 22, 12, 330, 22, 17, "white", true)
		stick.bar[col] = frame(bar, 4, 13, 5, 20, "ac")
		if col == 2 then
			stick[col].Position = UDim2.new(0.5, 24, 0, 12)
			stick.bar[col].Position = UDim2.new(0.5, 6, 0, 13)
		end
	end
	local p: Page = { frame = f, holder = holder, name = name, sections = {}, y = { 0, 0 }, tab = tab, icons = {}, stick = stick }
	pages[name] = p
	on(f:GetPropertyChangedSignal("CanvasPosition"), function()
		updateScroll(p)
	end)
	return p
end

type Sec = { page: Page, col: number, full: boolean?, info: any }
local function place(p: Page, inst: any, col: number, full: boolean?, y: number, h: number)
	inst.Position = UDim2.new(col == 2 and 0.5 or 0, col == 2 and -10 or 0, 0, y)
	inst.Size = full and UDim2.new(1, -28, 0, h) or UDim2.new(0.5, -20, 0, h)
end
local function section(p: Page, name: string, col: number): Sec
	local y = p.y[col] + (p.y[col] > 0 and 14 or 4)
	local h = frame(p.frame, 0, 0, 0, 0)
	place(p, h, col, false, y, 24)
	frame(h, 4, 2, 5, 20, "ac")
	outlined(text(h, name, 22, 0, 320, 24, 17, "white", true))
	p.y[col] = y + 38
	local info = { name = name, col = col, y = y, bottom = y + 38 }
	table.insert(p.sections, info)
	return { page = p, col = col, info = info }
end
-- Start both columns level again, with a divider.
local function band(p: Page, name: string?): Sec
	local y = math.max(p.y[1], p.y[2]) + 8
	local d = frame(p.frame, 0, 0, 0, 0, "ac", 0.7)
	place(p, d, 1, true, y, 1)
	y += 6
	if name then
		local t = text(p.frame, name, 0, 0, 100, 24, 17, "white", true)
		place(p, t, 1, true, y + 8, 24)
		t.TextXAlignment = Enum.TextXAlignment.Center
		outlined(t)
		y += 42
	end
	p.y = { y, y }
	return { page = p, col = 1, full = true, info = { bottom = 0 } }
end

local ROW, GAP = 72, 10
local rows: { any } = {}
local function row(s: Sec, class: string?): (any, number)
	local p = s.page
	local y = p.y[s.col]
	local r = new(class or "TextButton", {}, p.frame)
	place(p, r, s.col, s.full, y, ROW)
	r.BackgroundTransparency = 0.12
	if r:IsA("TextButton") then
		r.Text = ""
		r.AutoButtonColor = false
	end
	paint(r, "BackgroundColor3", "row")
	round(r, 3)
	table.insert(rows, r)
	p.y[s.col] = y + ROW + GAP
	if s.full then
		p.y[2] = p.y[1]
	end
	s.info.bottom = y + ROW
	p.frame.CanvasSize = UDim2.fromScale(0, math.max(p.y[1], p.y[2]) / 534)
	return r, y
end
local function labels(r: any, label: string, sub: string?, right: number)
	local a = text(r, label, 18, sub and 13 or 24, 100, 24, 17, "white", true)
	a.Size = UDim2.new(1, -18 - right, 0, 24)
	if sub then
		local b = text(r, sub, 18, 40, 100, 18, 13, "sub")
		b.Size = UDim2.new(1, -18 - right, 0, 18)
		return b
	end
	return nil
end
local onChange: (any) -> () = function() end
local togglePin: (string) -> () = function() end

local function register(c: any): any
	c.value = c.default
	V[c.id] = c.default
	controls[c.id] = c
	table.insert(controlList, c)
	return c
end
-- Check, store, redraw, then run the effect.
local function set(id: string, v: any)
	local c = controls[id]
	if not c or not c.check then
		return
	end
	v = c.check(v)
	if v == nil then
		return
	end
	c.value = v
	V[id] = v
	c.draw()
	if c.fn then
		c.fn(v)
	end
	onChange(c)
end
local function addPin(s: Sec, r: any, y: number, c: any, right: number)
	c.pinnable = true
	local b = button(r, 0, 18, 36, 36, function()
		togglePin(c.id)
	end)
	b.Position = UDim2.new(1, -right - 36, 0, 18)
	b.BackgroundTransparency = 0
	paint(b, "BackgroundColor3", "box")
	round(b, 2)
	c.pinIcon = icon(b, "pin", 7, 7, 22, "sub")
	c.pinIcon.Rotation = 40
	table.insert(s.page.icons, { f = c.pinIcon, y = y + 18, h = 36 })
end

type Opt = { pin: boolean?, short: string?, icon: string?, keep: boolean?, swatch: string? }
local function Toggle(s: Sec, id: string, label: string, sub: string?, default: boolean, fn: ((boolean) -> ())?, opt: Opt?)
	local o: Opt = opt or {}
	local r, y = row(s)
	local c: any
	labels(r, label, sub, (o.pin and 130 or 84) + (o.swatch and 46 or 0))
	local t = frame(r, 0, 0, 54, 28, "track")
	t.Position = UDim2.new(1, -74, 0, 22)
	circle(t)
	local knob = frame(t, 4, 4, 20, 20, "white")
	circle(knob)
	c = register({ id = id, label = label, page = s.page, y = y, kind = "toggle", default = default, fn = fn, opt = o })
	c.check = function(v: any)
		return if type(v) == "boolean" then v else nil
	end
	c.draw = function()
		paint(t, "BackgroundColor3", c.value and "ac" or "track")
		tween(knob, 0.15, { Position = UDim2.fromOffset(c.value and 30 or 4, 4) })
	end
	r.Activated:Connect(function()
		if V.clickSounds then
			clickSound:Play()
		end
		set(id, not c.value)
	end)
	if o.pin then
		addPin(s, r, y, c, 84)
	end
	if o.swatch then
		local sw = button(r, 0, 18, 36, 36, function()
			set(o.swatch :: string, V[o.swatch :: string] % #SWATCHES + 1)
		end)
		sw.Position = UDim2.new(1, -120, 0, 18)
		sw.BackgroundTransparency = 0
		round(sw, 2)
		register({
			id = o.swatch, label = label, page = s.page, y = y, kind = "swatch", default = 1, fn = fn,
			check = function(v: any)
				return if type(v) == "number" and SWATCHES[v] then v else nil
			end,
			draw = function()
				sw.BackgroundColor3 = Color3.fromHex(SWATCHES[V[o.swatch :: string]])
			end,
		})
		controls[o.swatch].draw()
	end
	c.draw()
	return c
end

local function Slider(s: Sec, id: string, label: string, min: number, max: number, default: number, unit: string?, fn: ((number) -> ())?, step: number?)
	local r, y = row(s)
	local by = step or 1
	local c = register({ id = id, label = label, page = s.page, y = y, kind = "slider", default = default, fn = fn })
	local l = text(r, label, 18, 9, 100, 26, 17, "white", true)
	l.Size = UDim2.new(1, -190, 0, 26)
	local val = text(r, "", 0, 9, 80, 26, 17, "white", true)
	val.Position = UDim2.new(1, -194, 0, 9)
	val.TextXAlignment = Enum.TextXAlignment.Right
	for i, sign in { -1, 1 } do
		local b = button(r, 0, 6, 44, 34, function()
			set(id, c.value + sign * by)
		end)
		b.Position = UDim2.new(1, i == 1 and -106 or -58, 0, 6)
		b.BackgroundTransparency = 0.2
		paint(b, "BackgroundColor3", "box")
		stroke(b, "edge", 1, 0.3)
		round(b, 2)
		frame(b, 16, 16, 12, 2, "white")
		if sign == 1 then
			frame(b, 21, 11, 2, 12, "white")
		end
	end
	local track = frame(r, 22, 52, 0, 8, "track")
	track.Size = UDim2.new(1, -44, 0, 8)
	circle(track)
	local bar = frame(track, 0, 0, 0, 8, "ac")
	circle(bar)
	local knob = new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(26, 26) }, track)
	paint(knob, "BackgroundColor3", "pale")
	circle(knob)
	local hole = frame(knob, 7, 7, 12, 12, "track")
	circle(hole)
	c.check = function(v: any)
		if type(v) ~= "number" or v ~= v then
			return nil
		end
		return math.clamp(math.round(v / by) * by, min, max)
	end
	c.draw = function()
		local a = (c.value - min) / (max - min)
		bar.Size = UDim2.fromScale(a, 1)
		knob.Position = UDim2.fromScale(a, 0.5)
		setText(val, tostring(c.value) .. (unit or ""))
	end
	-- Big invisible grab area so it works with a thumb.
	local grab = new("TextButton", rect(8, 40, 0, 32), r)
	grab.Size = UDim2.new(1, -16, 0, 32)
	grab.Text = ""
	grab.InputBegan:Connect(function(input: InputObject)
		local touch = input.UserInputType == Enum.UserInputType.Touch
		if not touch and input.UserInputType ~= Enum.UserInputType.MouseButton1 then
			return
		end
		s.page.frame.ScrollingEnabled = false
		local function at(x: number)
			local a = math.clamp((x - track.AbsolutePosition.X) / math.max(1, track.AbsoluteSize.X), 0, 1)
			local v = c.check(min + a * (max - min))
			if v ~= c.value then
				set(id, v)
			end
		end
		at(input.Position.X)
		local move, stop
		move = UserInputService.InputChanged:Connect(function(i: InputObject)
			if i == input or (not touch and i.UserInputType == Enum.UserInputType.MouseMovement) then
				at(i.Position.X)
			end
		end)
		stop = UserInputService.InputEnded:Connect(function(i: InputObject)
			if i == input or (not touch and i.UserInputType == input.UserInputType) then
				move:Disconnect()
				stop:Disconnect()
				s.page.frame.ScrollingEnabled = true
			end
		end)
	end)
	c.draw()
	return c
end

local function Dropdown(s: Sec, id: string, label: string, options: any, default: string, fn: ((string) -> ())?, opt: Opt?)
	local r, y = row(s)
	local c = register({ id = id, label = label, page = s.page, y = y, kind = "dropdown", default = default, fn = fn, opt = opt or {} })
	local box = frame(r, 10, 9, 0, 54, "box", 0.1)
	box.Size = UDim2.new(1, -20, 0, 54)
	stroke(box, "edge", 1, 0.3)
	round(box, 3)
	text(box, label, 14, 7, 280, 14, 11, "sub", true)
	local val = text(box, default, 14, 23, 100, 24, 17, "white", true)
	val.Size = UDim2.new(1, -60, 0, 24)
	local chev = icon(box, "chevron-down", 0, 15, 24, "white")
	chev.Position = UDim2.new(1, -36, 0, 15)
	table.insert(s.page.icons, { f = chev, y = y + 24, h = 24 })
	local function list(): { string }
		return if type(options) == "function" then options() else options
	end
	c.check = function(v: any)
		return if type(v) == "string" and (v == default or table.find(list(), v)) then v else nil
	end
	c.draw = function()
		setText(val, c.value)
	end
	r.Activated:Connect(function()
		local items = {}
		for _, name in list() do
			table.insert(items, {
				label = name,
				selected = name == c.value,
				color = if id == "theme" then Color3.fromHex(THEMES[name][4]) else nil,
				fn = function()
					set(id, name)
				end,
			})
		end
		if #items == 0 then
			notify(label, "Nothing to choose from yet")
			return
		end
		local k = winScale.Scale
		local at = (r.AbsolutePosition - inner.AbsolutePosition) / k
		local w = r.AbsoluteSize.X / k
		menuList(nil, at.X, math.clamp(at.Y + 66, 100, math.max(100, 610 - #items * 58)), w, items)
	end)
	return c
end

local function Action(s: Sec, id: string, label: string, sub: string?, fn: () -> (), opt: Opt?)
	local o: Opt = opt or {}
	local r, y = row(s)
	labels(r, label, sub, o.pin and 64 or 18)
	local c = register({ id = id, label = label, page = s.page, y = y, kind = "action", opt = o, press = fn })
	r.Activated:Connect(function()
		if V.clickSounds then
			clickSound:Play()
		end
		r.BackgroundTransparency = 0
		task.delay(0.12, function()
			r.BackgroundTransparency = 0.05 + (V.seeRows or 55) / 100 * 0.16
		end)
		fn()
	end)
	if o.pin then
		addPin(s, r, y, c, 20)
	end
	return c
end

local function Input(s: Sec, id: string, label: string, placeholder: string, default: string, fn: ((string) -> ())?)
	local r, y = row(s, "Frame")
	labels(r, label, nil, s.full and 270 or 180)
	local w = s.full and 250 or 160
	local box = text(r, "", 0, 14, w, 44, 16, "white", true, "TextBox")
	box.Position = UDim2.new(1, -w - 18, 0, 14)
	box.TextXAlignment = Enum.TextXAlignment.Center
	box.BackgroundTransparency = 0.1
	box.ClearTextOnFocus = false
	box.PlaceholderText = placeholder
	paint(box, "BackgroundColor3", "box")
	paint(box, "PlaceholderColor3", "dim")
	round(box, 2)
	local c = register({ id = id, label = label, page = s.page, y = y, kind = "input", default = default, fn = fn })
	c.check = function(v: any)
		return if type(v) == "string" then v else nil
	end
	c.draw = function()
		setText(box, c.value)
	end
	box.FocusLost:Connect(function()
		set(id, box.Text)
	end)
	c.draw()
	return c
end

-- ---------- character helpers ----------
local function body(): (Model?, Humanoid?, BasePart?)
	local char = me.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local root = char and char:FindFirstChild("HumanoidRootPart")
	return char, hum, root :: BasePart?
end
function F.others(): { string }
	local list = {}
	for _, p in Players:GetPlayers() do
		if p ~= me then
			table.insert(list, p.Name)
		end
	end
	return list
end
function F.rootOf(name: string): BasePart?
	local p = Players:FindFirstChild(name)
	local char = p and p:IsA("Player") and p.Character
	return char and char:FindFirstChild("HumanoidRootPart") :: BasePart?
end

local initialCamera = workspace.CurrentCamera
while not initialCamera do
	workspace:GetPropertyChangedSignal("CurrentCamera"):Wait()
	initialCamera = workspace.CurrentCamera
end

local original = {
	speed = game:GetService("StarterPlayer").CharacterWalkSpeed,
	jump = game:GetService("StarterPlayer").CharacterJumpPower,
	gravity = workspace.Gravity,
	fov = initialCamera.FieldOfView,
}
function F.applyMovement()
	local _, hum = body()
	if not hum then
		return
	end
	hum.WalkSpeed = V.walkSpeed or original.speed
	if V.jumpPower and V.jumpPower ~= controls.jumpPower.default then
		hum.UseJumpPower = true
		hum.JumpPower = V.jumpPower
	elseif controls.jumpPower then
		hum.UseJumpPower = game:GetService("StarterPlayer").CharacterUseJumpPower
		hum.JumpPower = original.jump
	end
end

-- Fly
local flying: any = nil
local vertical = { up = false, down = false }
function F.stopFly()
	if flying then
		flying.move:Destroy()
		flying.turn:Destroy()
		flying.att:Destroy()
		flying = nil
	end
end
function F.startFly()
	F.stopFly()
	local _, _, root = body()
	if not root then
		return
	end
	local att = new("Attachment", { Name = "EmberlineFly" }, root)
	flying = {
		att = att,
		move = new("LinearVelocity", { Name = "EmberlineFlyMove", Attachment0 = att, MaxForce = math.huge, VectorVelocity = Vector3.zero }, root),
		turn = new("AlignOrientation", {
			Name = "EmberlineFlyTurn", Mode = Enum.OrientationAlignmentMode.OneAttachment, Attachment0 = att, MaxTorque = math.huge, Responsiveness = 30,
		}, root),
	}
end

-- No-clip
local solid: { [BasePart]: boolean } = {}
function F.clipStep()
	local char = me.Character
	if not V.noclip or not char then
		return
	end
	for _, p in char:GetDescendants() do
		if p:IsA("BasePart") and p.CanCollide then
			solid[p] = true
			p.CanCollide = false
		end
	end
end
function F.stopClip()
	for p in solid do
		p.CanCollide = true
	end
	table.clear(solid)
end

-- Teleport
local busy = false
function F.travel(cf: CFrame)
	local _, _, root = body()
	if not root or busy then
		return
	end
	if V.travel == "Tween" then
		busy = true
		local time = math.max(0.05, (root.Position - cf.Position).Magnitude / math.max(1, V.tweenSpeed))
		root.Anchored = true
		local t = TweenService:Create(root, TweenInfo.new(time, Enum.EasingStyle.Linear), { CFrame = cf })
		t.Completed:Once(function()
			root.Anchored = false
			busy = false
		end)
		t:Play()
	else
		root.CFrame = cf
	end
end
local spots: { { name: string, cf: CFrame } } = {}
local spotCount = 0
function F.spotNames(): { string }
	local list = {}
	for _, s in spots do
		table.insert(list, s.name)
	end
	return list
end

-- Spin, float, big head, orbit
local extras: { [string]: any } = {}
function F.clearExtra(name: string)
	for _, inst in extras[name] or {} do
		inst:Destroy()
	end
	extras[name] = nil
end
function F.applySpin()
	F.clearExtra("spin")
	local _, _, root = body()
	if V.spin and root then
		local att = new("Attachment", { Name = "EmberlineSpin" }, root)
		extras.spin = { att, new("AngularVelocity", {
			Attachment0 = att, MaxTorque = math.huge, AngularVelocity = Vector3.new(0, V.spinSpeed, 0), RelativeTo = Enum.ActuatorRelativeTo.World,
		}, root) }
	end
end
function F.applyFloat()
	F.clearExtra("float")
	local _, _, root = body()
	if V.float and root then
		local att = new("Attachment", { Name = "EmberlineFloat" }, root)
		extras.float = { att, new("VectorForce", {
			Attachment0 = att, ApplyAtCenterOfMass = true, RelativeTo = Enum.ActuatorRelativeTo.World,
			Force = Vector3.new(0, root.AssemblyMass * workspace.Gravity * 0.85, 0),
		}, root) }
	end
end
local headWas: any = nil
function F.applyHead()
	if headWas then
		headWas.inst[headWas.prop] = headWas.value
		headWas = nil
	end
	local char = me.Character
	local head = char and char:FindFirstChild("Head")
	if V.bigHead and head and head:IsA("BasePart") then
		local mesh = head:FindFirstChildOfClass("SpecialMesh")
		local inst: any, prop = mesh or head, mesh and "Scale" or "Size"
		headWas = { inst = inst, prop = prop, value = inst[prop] }
		inst[prop] = inst[prop] * 2.2
	end
end
local held: { any } = {}
function F.dropHeld()
	for _, h in held do
		h.align:Destroy()
		h.att:Destroy()
		if h.part.Parent then
			h.part.CanCollide = h.collide
		end
	end
	table.clear(held)
end
function F.grabParts(root: BasePart)
	for i = #held, 1, -1 do
		if not held[i].part.Parent or held[i].part.Anchored then
			held[i].align:Destroy()
			held[i].att:Destroy()
			table.remove(held, i)
		end
	end
	while #held > V.orbitCount do
		local h = table.remove(held)
		h.align:Destroy()
		h.att:Destroy()
		h.part.CanCollide = h.collide
	end
	if #held >= V.orbitCount then
		return
	end
	local have = {}
	for _, h in held do
		have[h.part] = true
	end
	for _, p in workspace:GetPartBoundsInRadius(root.Position, 80) do
		if #held >= V.orbitCount then
			break
		end
		local model = p:FindFirstAncestorWhichIsA("Model")
		local living = false
		while model and model ~= workspace do
			living = living or model:FindFirstChildOfClass("Humanoid") ~= nil
			model = model:FindFirstAncestorWhichIsA("Model")
		end
		if not p.Anchored and not have[p] and not living and p.AssemblyRootPart == p and p:IsA("BasePart") then
			local att = new("Attachment", { Name = "EmberlineOrbit" }, p)
			local align = new("AlignPosition", {
				Mode = Enum.PositionAlignmentMode.OneAttachment, Attachment0 = att, ApplyAtCenterOfMass = true,
				MaxForce = math.huge, Responsiveness = 60, Position = p.Position,
			}, p)
			table.insert(held, { part = p, att = att, align = align, collide = p.CanCollide })
			p.CanCollide = false
		end
	end
end

-- Visuals
local marks: { [Player]: any } = {}
function F.clearMark(p: Player)
	if marks[p] then
		marks[p].glow:Destroy()
		marks[p].tag:Destroy()
		marks[p] = nil
	end
end
function F.updateMarks()
	local _, _, root = body()
	for p in marks do
		if p.Parent ~= Players then
			F.clearMark(p)
		end
	end
	for _, p in Players:GetPlayers() do
		local char = p.Character
		local head = char and char:FindFirstChild("Head")
		if p ~= me and char and head and (V.highlights or V.names or V.distances) then
			local m = marks[p]
			if not m or m.char ~= char then
				F.clearMark(p)
				local glow = new("Highlight", { Adornee = char, FillTransparency = 0.7, OutlineTransparency = 0 }, gui)
				local tag = new("BillboardGui", {
					Adornee = head, Size = UDim2.fromOffset(200, 40), StudsOffset = Vector3.new(0, 2.6, 0), AlwaysOnTop = true,
				}, gui)
				local label = new("TextLabel", { Size = UDim2.fromScale(1, 1), TextColor3 = WHITE, TextSize = 14, TextStrokeTransparency = 0.4, FontFace = fontOf(true) }, tag)
				m = { char = char, glow = glow, tag = tag, label = label }
				marks[p] = m
			end
			m.glow.Enabled = V.highlights
			m.glow.FillColor, m.glow.OutlineColor = P.ac, P.pale
			local parts = {}
			if V.names then
				table.insert(parts, p.DisplayName)
			end
			if V.distances and root then
				table.insert(parts, math.floor((head.Position - root.Position).Magnitude) .. " studs")
			end
			m.label.Text = table.concat(parts, "  ")
		else
			F.clearMark(p)
		end
	end
end
local lightWas: any = nil
function F.applyBright(onNow: boolean)
	local props = { Brightness = 2, ClockTime = 14, FogEnd = 1e6, GlobalShadows = false, Ambient = Color3.fromRGB(178, 178, 178), OutdoorAmbient = Color3.fromRGB(178, 178, 178) }
	if onNow and not lightWas then
		lightWas = {}
		for k, v in props do
			lightWas[k] = (game:GetService("Lighting") :: any)[k];
			(game:GetService("Lighting") :: any)[k] = v
		end
	elseif not onNow and lightWas then
		for k, v in lightWas do
			(game:GetService("Lighting") :: any)[k] = v
		end
		lightWas = nil
	end
end

-- ---------- feature tabs ----------
do
	local p = newPage("Player", "user-round")
	local a, b = section(p, "Movement", 1), section(p, "Flight", 2)
	Slider(a, "walkSpeed", "WalkSpeed", 0, 200, math.clamp(math.round(original.speed), 0, 200), nil, F.applyMovement)
	Slider(a, "jumpPower", "Jump Power", 0, 300, math.clamp(math.round(original.jump), 0, 300), nil, F.applyMovement)
	Slider(a, "gravity", "Gravity", 0, 400, math.clamp(math.round(original.gravity), 0, 400), nil, function(v)
		workspace.Gravity = if v == controls.gravity.default then original.gravity else v
		F.applyFloat()
	end)
	Toggle(a, "infJump", "Infinite Jump", "Jump again in mid-air", false, nil, { pin = true, short = "Inf Jump", icon = "arrow-up" })
	Toggle(b, "fly", "Fly", "Up and Down to climb", false, function(v)
		if v then
			F.startFly()
		else
			F.stopFly()
		end
	end, { pin = true, icon = "plane" })
	Slider(b, "flySpeed", "Fly Speed", 10, 300, 80)
	Toggle(b, "noclip", "No-Clip", "Walk through walls", false, function(v)
		if not v then
			F.stopClip()
		end
	end, { pin = true, icon = "ghost" })
end
do
	local p = newPage("Teleport", "map-pin")
	local a, b = section(p, "Saved Positions", 1), section(p, "Players & Travel", 2)
	Action(a, "savePos", "Save Position", "Saves where you are standing", function()
		local _, _, root = body()
		if root then
			spotCount += 1
			table.insert(spots, { name = "Spot " .. spotCount, cf = root.CFrame })
			set("spot", "Spot " .. spotCount)
			notify("Position saved", "Spot " .. spotCount)
		end
	end, { pin = true, short = "Save", icon = "save" })
	Dropdown(a, "spot", "Saved Positions", F.spotNames, "None", nil, { keep = false })
	Action(a, "goPos", "Go To Position", "Moves you to the selected spot", function()
		for _, s in spots do
			if s.name == V.spot then
				F.travel(s.cf)
				return
			end
		end
		notify("No position selected", "Save one first")
	end, { pin = true, short = "Go", icon = "map-pin" })
	Action(a, "delPos", "Delete Position", "Removes the selected spot", function()
		for i, s in spots do
			if s.name == V.spot then
				table.remove(spots, i)
				set("spot", spots[1] and spots[1].name or "None")
				return
			end
		end
	end)
	Toggle(a, "tapTp", "Tap To Teleport", "Tap the ground to move there", false, nil, { pin = true, short = "Tap TP", icon = "map-pin" })
	Dropdown(b, "tpPlayer", "Player", F.others, "None", nil, { keep = false })
	Action(b, "goPlayer", "Go To Player", "Moves you next to them", function()
		local r = F.rootOf(V.tpPlayer)
		if r then
			F.travel(r.CFrame * CFrame.new(3, 0, 3))
		else
			notify("Pick a player first")
		end
	end, { pin = true, short = "To Player", icon = "users" })
	Dropdown(b, "travel", "Travel Method", { "Instant", "Tween" }, "Instant")
	Slider(b, "tweenSpeed", "Tween Speed", 10, 500, 150)
end
do
	local p = newPage("Visuals", "eye")
	local a, b = section(p, "Players", 1), section(p, "Camera & Light", 2)
	Toggle(a, "highlights", "Player Highlights", "Outlines through walls", false, F.updateMarks, { pin = true, short = "Outlines", icon = "eye" })
	Toggle(a, "names", "Name Labels", nil, false, F.updateMarks, { pin = true, short = "Names", icon = "user-round" })
	Toggle(a, "distances", "Distance Labels", nil, false, F.updateMarks, { pin = true, short = "Distance", icon = "map-pin" })
	Toggle(b, "bright", "Full Bright", "Removes shadows and fog", false, F.applyBright, { pin = true, short = "Bright", icon = "eye" })
	Slider(b, "fov", "Field of View", 30, 120, math.round(original.fov), nil, function(v)
		local camera = workspace.CurrentCamera
		if camera then
			camera.FieldOfView = v
		end
	end)
end
do
	local p = newPage("Troll", "orbit")
	local a, b = section(p, "Orbit Parts", 1), section(p, "Character", 2)
	Toggle(a, "orbit", "Orbit Parts", "Loose parts circle around you", false, function(v)
		if not v then
			F.dropHeld()
		end
	end, { pin = true, short = "Orbit", icon = "orbit" })
	Slider(a, "orbitRadius", "Orbit Radius", 4, 40, 12)
	Slider(a, "orbitSpeed", "Orbit Speed", 1, 20, 6)
	Slider(a, "orbitHeight", "Orbit Height", -5, 25, 3)
	Slider(a, "orbitCount", "Part Count", 1, 50, 20)
	Toggle(b, "spin", "Spin", nil, false, F.applySpin, { pin = true, icon = "rotate-cw" })
	Slider(b, "spinSpeed", "Spin Speed", 1, 100, 25, nil, F.applySpin)
	Toggle(b, "orbitPlayer", "Orbit Player", "You circle the selected player", false, nil, { pin = true, short = "Orbit Plr", icon = "users" })
	Dropdown(b, "orbitTarget", "Player", F.others, "None", nil, { keep = false })
	Toggle(b, "float", "Float", "Low gravity hover", false, F.applyFloat, { pin = true, icon = "arrow-up" })
	Toggle(b, "bigHead", "Big Head", "Only you can see it", false, F.applyHead, { pin = true, icon = "user-round" })
end

-- ---------- anti-cheat tests ----------
-- Each test does the thing openly, waits, and reports whether anything pushed back.
local caughtCount, runCount = 0, 0
do
local testing = false
local tests: { { name: string, run: (Humanoid, BasePart) -> boolean } }
local function pushedBack(hum: Humanoid, root: BasePart, time: number, check: () -> boolean): boolean
	local stop = os.clock() + time
	while os.clock() < stop do
		if not root.Parent or hum.Health <= 0 or check() then
			return true
		end
		task.wait()
	end
	return false
end
local function moveTest(hum: Humanoid, root: BasePart, how: (CFrame, CFrame) -> ()): boolean
	local from = root.CFrame
	local to = from + from.LookVector * 50 + Vector3.new(0, 4, 0)
	how(from, to)
	local caught = pushedBack(hum, root, 1.5, function()
		return (root.Position - from.Position).Magnitude < 15
	end)
	if root.Parent then
		root.CFrame = from
	end
	return caught
end
tests = {
	{ name = "Speed", run = function(hum, root)
		hum.WalkSpeed = 120
		local caught = pushedBack(hum, root, 2.5, function()
			return hum.WalkSpeed < 119
		end)
		F.applyMovement()
		return caught
	end },
	{ name = "Jump", run = function(hum, root)
		hum.UseJumpPower = true
		hum.JumpPower = 200
		hum.Jump = true
		local caught = pushedBack(hum, root, 2.5, function()
			return hum.JumpPower < 199
		end)
		F.applyMovement()
		return caught
	end },
	{ name = "Teleport", run = function(hum, root)
		return moveTest(hum, root, function(_, to)
			root.CFrame = to
		end)
	end },
	{ name = "Tween", run = function(hum, root)
		return moveTest(hum, root, function(from, to)
			local t0 = os.clock()
			repeat
				root.CFrame = from:Lerp(to, math.min(1, (os.clock() - t0) / 0.6))
				task.wait()
			until os.clock() - t0 >= 0.6
		end)
	end },
	{ name = "Fly", run = function(hum, root)
		local was = V.fly
		local from = root.CFrame
		F.startFly()
		root.CFrame = from + Vector3.new(0, 15, 0)
		local caught = pushedBack(hum, root, 2.5, function()
			return not flying or not flying.move.Parent or root.Position.Y < from.Position.Y + 6
		end)
		if not was then
			F.stopFly()
		end
		return caught
	end },
	{ name = "No-Clip", run = function(hum, root)
		-- Walks through a wall that only exists on your screen.
		local was = V.noclip
		local from = root.CFrame
		local wall = new("Part", { Name = "EmberlineTestWall", Anchored = true, Size = Vector3.new(12, 12, 2), CFrame = from * CFrame.new(0, 2, -8), Transparency = 0.5 }, workspace)
		V.noclip = true
		local t0 = os.clock()
		local caught = pushedBack(hum, root, 1.6, function()
			local a = (os.clock() - t0) / 1.5
			local want = from * CFrame.new(0, 0, -16 * math.min(1, a))
			local off = a > 0.2 and (root.Position - want.Position).Magnitude > 8
			root.CFrame = want
			return off
		end)
		V.noclip = was
		if not was then
			F.stopClip()
		end
		wall:Destroy()
		if root.Parent then
			root.CFrame = from
		end
		return caught
	end },
	{ name = "Presence", run = function(hum, root)
		local g = new("ScreenGui", { Name = "EmberlineTestGui", ResetOnSpawn = false }, me:WaitForChild("PlayerGui"))
		local m = new("BodyVelocity", { Name = "EmberlineTestMover", MaxForce = Vector3.zero, Velocity = Vector3.zero }, root)
		local caught = pushedBack(hum, root, 3, function()
			return not g.Parent or not m.Parent
		end)
		g:Destroy()
		m:Destroy()
		return caught
	end },
}
local function runTests(list: { any })
	if testing then
		notify("A test is already running")
		return
	end
	testing = true
	task.spawn(function()
		for _, t in list do
			local _, hum, root = body()
			if not alive then
				break
			elseif not hum or not root or hum.Health <= 0 then
				results[t.name](nil, "No character, try again")
			else
				print("[Emberline] Running test:", t.name) -- if you get kicked, this is the test that did it
				results[t.name](nil, "Running")
				local ok, caught = pcall(t.run, hum, root)
				if ok then
					results[t.name](caught, caught and "Caught" or "No reaction seen")
					notify(t.name .. " test: " .. (caught and "Caught" or "No reaction seen"))
				else
					results[t.name](nil, "Test failed, see console")
					warn("[Emberline]", t.name, caught)
				end
				task.wait(0.5)
				local char = me.Character
				if not char or not char:FindFirstChildOfClass("Humanoid") or (char:FindFirstChildOfClass("Humanoid") :: Humanoid).Health <= 0 then
					me.CharacterAdded:Wait()
					task.wait(1)
				end
			end
		end
		testing = false
	end)
end

local verdict: { [string]: boolean } = {}
do
	local p = newPage("AC Tests", "shield-check")
	local a, b = section(p, "Tests", 1), section(p, "Run", 2)
	for _, t in tests do
		local r = row(a, "Frame")
		local sub = labels(r, t.name, "Not run", 110)
		local go = button(r, 0, 17, 76, 38, function()
			runTests({ t })
		end)
		go.Position = UDim2.new(1, -96, 0, 17)
		go.BackgroundTransparency = 0
		paint(go, "BackgroundColor3", "ac")
		round(go, 3)
		local l = text(go, "Run", 0, 0, 76, 38, 15, "ink", true)
		l.TextXAlignment = Enum.TextXAlignment.Center
		results[t.name] = function(caught: boolean?, msg: string)
			setText(sub, msg)
			paint(sub, "TextColor3", caught and "pale" or "sub")
			if caught ~= nil then
				verdict[t.name] = caught
			end
			caughtCount, runCount = 0, 0
			for _, v in verdict do
				runCount += 1
				caughtCount += v and 1 or 0
			end
		end
	end
	Action(b, "runAll", "Run All Tests", "Runs each test in order", function()
		runTests(tests)
	end, { pin = true, short = "Run Tests", icon = "shield-check" })
	Action(b, "clearTests", "Clear Results", nil, function()
		table.clear(verdict)
		for _, t in tests do
			results[t.name](nil, "Not run")
		end
	end)
end

-- ---------- closed-menu HUD ----------
local setOpen: (boolean) -> () = function() end
local isOpen = true
local openBtn = button(gui, 0, 0, 106, 106, function() end)
openBtn.Position = UDim2.new(0, 24, 0.42, 0)
openBtn.ZIndex = 5
openBtn.BackgroundTransparency = 0
paint(openBtn, "BackgroundColor3", "box")
new("UICorner", { CornerRadius = UDim.new(0.23, 0) }, openBtn)
stroke(openBtn, "ac", 2)
local openScale = new("UIScale", {}, openBtn)
logo(openBtn, 25, 23, 56)
local openMoved = draggable(openBtn, openBtn, function()
	return V.buttonMode ~= "Locked Button"
end)

local function panel(x: number, y: number, w: number, h: number): (any, any)
	local f = frame(hud, x, y, w, h, "box", 0.08)
	f.Active = true
	round(f, 5)
	stroke(f, "ac", 1.5, 0.35)
	return f, new("UIScale", {}, f)
end
local stats, statsScale = panel(0, 0, 380, 52)
stats.AnchorPoint = Vector2.new(0.5, 0)
stats.Position = UDim2.new(0.5, 0, 0, 12)
local statsText = text(stats, "", 0, 0, 380, 52, 18, "white", true)
statsText.TextXAlignment = Enum.TextXAlignment.Center
local quick, quickScale = panel(0, 0, 540, 72)
quick.AnchorPoint = Vector2.new(0.5, 1)
local QUICK_POS = UDim2.new(0.5, 0, 1, -14)
quick.Position = QUICK_POS
logo(quick, 18, 15, 40)
local quickHead = text(quick, "", 76, 12, 446, 24, 17, "white", true)
local quickSub = text(quick, "", 76, 38, 446, 20, 13, "sub")
do
local quickMoved: any
local quickBtn = button(quick, 0, 0, 540, 72, function()
	if V.quickOpens == "Open on Tap" and not quickMoved() then
		setOpen(true)
	end
end)
quickMoved = draggable(quickBtn, quick, function()
	return V.dragQuick
end)
end
local keys, keysScale = panel(0, 0, 330, 226)
keys.AnchorPoint = Vector2.new(1, 0)
keys.Position = UDim2.new(1, -16, 0.16, 0)
draggable(keys, keys)
frame(keys, 16, 16, 5, 20, "ac")
text(keys, "Active Keybinds", 32, 14, 280, 24, 17, "white", true)
local KEYS = { { "Menu Key" }, { "Fly", "fly", "G" }, { "No-Clip", "noclip", "N" }, { "Spin", "spin", "J" } }
local menuKeyText: any
for i, k in KEYS do
	local r = frame(keys, 12, 4 + i * 44, 306, 40, "row", 0.3)
	round(r, 3)
	text(r, k[1], 12, 0, 150, 40, 17, "white", true)
	local t = text(r, k[3] or "", 150, 0, 144, 40, 14, "pale", true)
	t.TextXAlignment = Enum.TextXAlignment.Right
	if i == 1 then
		menuKeyText = t
	end
end
local boxes: { any } = {}
for i, name in { "WalkSpeed", "Tests caught" } do
	local f, sc = panel(0, 0, 180, 86)
	f.AnchorPoint = Vector2.new(i == 1 and 1 or 0, 0)
	f.Position = UDim2.new(0.5, i == 1 and -5 or 5, 0, 74)
	text(f, name, 18, 12, 150, 18, 13, "sub")
	boxes[i] = { f = f, scale = sc, value = text(f, "", 18, 34, 150, 38, 28, "white", true), stroke = f:FindFirstChildOfClass("UIStroke") }
	draggable(f, f, function()
		return not V.lockStats
	end)
end
local flyPad = frame(hud, 0, 0, 90, 190)
flyPad.AnchorPoint = Vector2.new(1, 1)
flyPad.Position = UDim2.new(1, -150, 1, -30)
local flyScale = new("UIScale", {}, flyPad)
for i, dir in { "up", "down" } do
	local b = new("TextButton", rect(0, (i - 1) * 98, 90, 90), flyPad)
	b.Text = ""
	b.AutoButtonColor = false
	b.BackgroundTransparency = 0.15
	paint(b, "BackgroundColor3", "box")
	round(b, 14)
	stroke(b, "ac", 1.5, 0.3)
	icon(b, "arrow-" .. dir, 25, 25, 40, "white")
	b.InputBegan:Connect(function(input: InputObject)
		if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
			(vertical :: any)[dir] = true
		end
	end)
	b.InputEnded:Connect(function(input: InputObject)
		if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
			(vertical :: any)[dir] = false
		end
	end)
end

-- Pinned buttons
local pins: { [string]: any } = {}
local pinOrder: { string } = {}
function F.drawPin(id: string)
	local pin, c = pins[id], controls[id]
	if not pin then
		return
	end
	local active = c.kind == "toggle" and c.value
	paint(pin.b, "BackgroundColor3", active and "ac" or "box")
	paint(pin.label, "TextColor3", active and "ink" or "white")
	paintIcon(pin.icon, active and "ink" or "white")
	pin.b.BackgroundTransparency = V.pinFade / 100
	pin.corner.CornerRadius = if V.pinStyle == "Circle" then UDim.new(0.5, 0) else UDim.new(0, V.pinRound * 1.4)
	pin.stroke.Thickness = V.pinGlow and active and 1.5 + V.pinGlowSize / 40 or 1.5
	pin.stroke.Transparency = V.pinGlow and active and 0.1 or 0.4
	pin.label.Visible = V.pinStyle ~= "Circle"
	pin.icon.Position = UDim2.fromOffset(36, V.pinStyle == "Circle" and 36 or 20)
end
function F.layoutPins()
	for i, id in pinOrder do
		pins[id].b.Position = UDim2.new(0.5, (i - (#pinOrder + 1) / 2) * 136 * pins[id].scale.Scale, 1, -100 * quickScale.Scale - 10)
	end
end
togglePin = function(id: string)
	local c = controls[id]
	if not c or not c.pinnable then
		return
	end
	if pins[id] then
		wipe(pins[id].b)
		pins[id] = nil
		table.remove(pinOrder, table.find(pinOrder, id) :: number)
		paintIcon(c.pinIcon, "sub")
	else
		local moved: any
		local b = button(hud, 0, 0, 112, 112, function()
			if moved() then
				return
			end
			if c.kind == "toggle" then
				set(id, not c.value)
			else
				c.press()
			end
		end)
		b.AnchorPoint = Vector2.new(0.5, 1)
		b.BackgroundTransparency = 0
		moved = draggable(b, b, function()
			return not V.lockPins
		end)
		local label = text(b, c.opt.short or c.label, 4, 72, 104, 24, 15, "white", true)
		label.TextXAlignment = Enum.TextXAlignment.Center
		local st = stroke(b, "ac", 1.5, 0.4)
		pins[id] = { b = b, label = label, icon = icon(b, c.opt.icon or "pin", 36, 20, 40), stroke = st, corner = new("UICorner", {}, b), scale = new("UIScale", {}, b) }
		pins[id].scale.Scale = quickScale.Scale * V.pinSize / 58
		table.insert(pinOrder, id)
		paintIcon(c.pinIcon, "ac")
		F.drawPin(id)
	end
	F.layoutPins()
	onChange(c)
end

function F.lowLag(): boolean
	return V.lowLagMode == "On" or (V.lowLagMode == "Auto" and fps < V.lowLagBelow)
end
function F.refreshHud()
	stats.Visible = V.statsBar and not isOpen
	quick.Visible = V.quickBar and not isOpen
	keys.Visible = V.keybindHud and not isOpen
	for _, b in boxes do
		b.f.Visible = V.statStyle ~= "Off" and not isOpen
		b.f.BackgroundTransparency = V.statStyle == "Plain" and 1 or 0.08
		b.stroke.Enabled = V.statStyle ~= "Plain"
	end
	for _, pin in pins do
		pin.b.Visible = not isOpen
	end
	flyPad.Visible = V.fly and UserInputService.TouchEnabled and not isOpen
	local where = V.showToggleOn == "Both" or (V.showToggleOn == "Mobile") == UserInputService.TouchEnabled
	openBtn.Visible = not isOpen and (touchOnly or (V.mobileButton and where)) -- on a phone it is the only way back in
	ambience.Visible = V.ambience and (isOpen or not V.onlyOpen) and not F.lowLag()
	setText(menuKeyText, V.menuKey)
	local ping = math.floor(me:GetNetworkPing() * 1000 + 0.5)
	local parts = {}
	if V.statsShows:find("Ping") then
		table.insert(parts, "Ping " .. ping .. " ms")
	end
	if V.statsShows:find("FPS") then
		table.insert(parts, "FPS " .. math.floor(fps + 0.5))
	end
	if V.statsShows:find("Players") then
		table.insert(parts, "Players " .. #Players:GetPlayers() .. "/" .. Players.MaxPlayers)
	end
	setText(statsText, table.concat(parts, "    "))
	local active = {}
	for _, c in controlList do
		if c.kind == "toggle" and c.value and c.page.name ~= "Settings" then
			table.insert(active, translate(c.label))
		end
	end
	local what = #active > 0 and table.concat(active, ", ") or "Nothing turned on"
	local pinned = "WalkSpeed " .. V.walkSpeed .. "  Gravity " .. V.gravity
	setText(quickHead, V.quickShows == "Pinned Stats" and "Stats" or "What's On")
	setText(quickSub, V.quickShows == "Pinned Stats" and pinned or V.quickShows == "What's On" and what or what .. "  |  " .. pinned)
	local _, hum = body()
	setText(boxes[1].value, hum and tostring(math.floor(hum.WalkSpeed + 0.5)) or "-")
	setText(boxes[2].value, caughtCount .. " of " .. runCount)
end

-- ---------- atmospheres ----------
local ATMOS: { [string]: any } = {
	Embers = { n = 36, roles = { "ac", "pale" }, size = { 2, 5 }, vy = -34, vx = 6 },
	Christmas = { n = 40, roles = { "white" }, size = { 4, 10 }, vy = 38, vx = 8 },
	Kitty = { n = 16, roles = { "pale" }, size = { 10, 18 }, vy = -12, vx = 5 },
	["Ash Fog"] = { n = 26, roles = { "sub", "dim" }, size = { 2, 6 }, vy = 14, vx = 20, tint = true },
	["Cyber Grid"] = { n = 18, roles = { "pale", "ac" }, size = { 3, 4 }, vy = 0, vx = 160, wide = true, grid = true },
	Autumn = { n = 26, roles = { "ac", "pale", "hi" }, size = { 10, 18 }, vy = 42, vx = 26, leaf = true },
}
local ATMOS_NAMES = { "Embers", "Christmas", "Kitty", "Ash Fog", "Cyber Grid", "Autumn" }
local flakes: { any } = {}
do
local deco = frame(win, 0, 0, 1040, 656)
deco.ZIndex = 6
local function blob(parent: any, x: number, y: number, w: number, h: number, color: string, r: number?): any
	local f = new("Frame", rect(x, y, w, h), parent)
	f.BackgroundColor3 = Color3.fromHex(color)
	new("UICorner", { CornerRadius = r and UDim.new(0, r) or UDim.new(1, 0) }, f)
	return f
end
local function rod(parent: any, a: number, b: number, c: number, d: number, w: number, color: string)
	local f = line(parent, a, b, c, d, w, "ac")
	painted[f] = nil
	f.BackgroundColor3 = Color3.fromHex(color)
	circle(f)
end
local function buildDeco()
	wipeChildren(deco)
	if not V.ambience then
		return
	end
	if V.atmosphere == "Christmas" then
		for _, side in { 1, -1 } do
			local bx = 520 - side * 310
			for pass, w in { 28, 20 } do
				local color = pass == 1 and "3a1a12" or "a9713f"
				for _, s in { { 0, 0, -26, -38 }, { -26, -38, -62, -66 }, { -30, -42, -30, -108 }, { -52, -61, -98, -86 } } do
					rod(deco, bx + s[1] * side, s[2], bx + s[3] * side, s[4], w, color)
				end
			end
		end
		local cane = blob(deco, 44, -12, 952, 28, "fff4ee", 14)
		cane.ClipsDescendants = true
		for i = 0, 20 do
			blob(cane, 14 + i * 44, 0, 22, 28, "d93440", 0)
		end
		for _, x in { 110, 340, 660 } do
			for i, r in { 26, 38, 30 } do
				blob(deco, x + i * 24, -8 - r / 2, r * 1.5, r, "ffffff")
			end
		end
		for i, q in { { -46, 0 }, { 6, 0 } } do
			blob(deco, 404 + q[1], -14, 42, 34, "e23b45", 12).Rotation = i == 1 and 14 or -14
		end
		blob(deco, 394, -8, 24, 24, "b92532")
		blob(deco, 380, 18, 52, 52, "f3b72f")
		blob(deco, 401, 48, 10, 10, "3a1a12")
		for _, h in { { 880, -2 }, { 900, 2 }, { 891, -18 } } do
			blob(deco, h[1], h[2], 22, 22, "e23b45")
		end
	elseif V.atmosphere == "Kitty" then
		for _, side in { 1, -1 } do
			for pass = 1, 2 do
				local w, h = pass == 1 and 136 or 76, pass == 1 and 116 or 76
				for i = 0, 28 do -- a triangle made of slices
					local a = (i + 1) / 29
					local f = frame(deco, 520 - side * 370 - w * a / 2, -h + i * h / 29, w * a, h / 29 + 1, pass == 1 and "box" or "ac")
					f.ZIndex = pass
				end
			end
			local edge = side == 1 and 0 or 1040
			for _, q in { { 340, 318 }, { 414, 414 }, { 486, 508 } } do
				rod(deco, edge, q[1], edge - side * 120, q[2], 9, "f6cfc3")
			end
		end
		blob(deco, 54, -10, 932, 26, "f6cfc3", 13).ZIndex = 3
		for i = 0, 22 do
			blob(deco, 60 + i * 40, -26, 42, 36, "f6cfc3").ZIndex = 3
		end
		for i = 1, 2 do
			local bow = frame(deco, 800 + (i - 1) * 48, -44, 52, 42, "ac")
			new("UICorner", { CornerRadius = UDim.new(0, 14) }, bow)
			bow.Rotation = i == 1 and 16 or -16
			bow.ZIndex = 4
		end
		local knot = frame(deco, 836, -36, 28, 28, "pale")
		circle(knot)
		knot.ZIndex = 5
	end
end
function F.buildAmbience()
	wipeChildren(ambience)
	table.clear(flakes)
	buildDeco()
	local a = ATMOS[V.atmosphere]
	local fade = V.ambienceFade / 100
	if a.tint then
		local t = frame(ambience, 0, 0, 0, 0, "lo", 0.55 + fade * 0.4)
		t.Size = UDim2.fromScale(1, 1)
	end
	if a.grid then
		for i = 1, 24 do
			local l = frame(ambience, 0, 0, 0, 0, "ac", 0.7 + fade * 0.28)
			l.Position = UDim2.fromScale(i / 25, 0)
			l.Size = UDim2.new(0, 1, 1, 0)
			if i <= 11 then
				local h = frame(ambience, 0, 0, 0, 0, "ac", 0.7 + fade * 0.28)
				h.Position = UDim2.fromScale(0, i / 12)
				h.Size = UDim2.new(1, 0, 0, 1)
			end
		end
	end
	for i = 1, a.n do
		local size = a.size[1] + math.random() * (a.size[2] - a.size[1])
		local f = frame(ambience, 0, 0, a.wide and 60 or size, a.leaf and size * 0.55 or size, a.roles[i % #a.roles + 1], fade)
		if not a.wide then
			circle(f)
		end
		local y = math.random()
		table.insert(flakes, { f = f, x = math.random(), y = a.grid and math.random(1, 11) / 12 or y, k = 0.5 + math.random(), spin = a.leaf and math.random(-90, 90) or 0 })
	end
end

end

-- ---------- settings ----------
function F.applyScale()
	local cam = workspace.CurrentCamera
	local v = gui.AbsoluteSize
	if v.X < 1 and cam then
		v = cam.ViewportSize
	end
	local base = math.clamp(math.min(v.X / 1160, v.Y / 720), 0.2, 1)
	winScale.Scale = math.min(base * V.menuSize / 90, math.max(0.2, math.min(v.X / 1050, v.Y / 664)))
	local h = math.clamp(math.min(v.X / 1500, v.Y / 760), 0.35, 1)
	statsScale.Scale, quickScale.Scale = h * V.barSize / 100, h * V.barSize / 100
	keysScale.Scale, flyScale.Scale = h, math.max(h, 0.6)
	popupScale.Scale = h * V.popupSize / 100
	openScale.Scale = V.toggleSize / 80
	for _, b in boxes do
		b.scale.Scale = h * V.statSize / 100
	end
	for _, pin in pins do
		pin.scale.Scale = quickScale.Scale * V.pinSize / 58
	end
	F.layoutPins()
	if pages[current] then
		updateScroll(pages[current])
	end
end
function F.applyTexts()
	for t, info in texts do
		t.TextSize = info.size * V.fontSize / 90
		t.FontFace = fontOf(info.bold)
		if words[t] then
			t.Text = translate(words[t])
		end
	end
end
function F.applyLook()
	repaint()
	for c, base in corners do
		c.CornerRadius = UDim.new(0, base * ({ Sharp = 1, Round = 2.6, Soft = 4 })[V.corners])
	end
	outlineGradient.Enabled = V.outline == "Rainbow"
	if V.outline == "Rainbow" then
		painted[win] = nil
		win.BackgroundColor3 = Color3.new(1, 1, 1)
	else
		paint(win, "BackgroundColor3", V.outline == "Accent" and "ac" or "lo")
	end
	local id = BACKGROUNDS[V.theme]
	local useImage = id ~= nil and id ~= "" and not V.customAccent
	lavaImage.Image = useImage and id or ""
	lavaImage.Visible = useImage and V.lavaCrack
	lavaLines.Visible = V.lavaCrack and not useImage
	local see = V.seeMenu / 100
	inner.BackgroundTransparency, lavaTint.BackgroundTransparency = see, see
	lavaImage.ImageTransparency = math.max(see, (100 - V.glow) / 130)
	win.BackgroundTransparency = see
	for _, r in rows do
		r.BackgroundTransparency = 0.05 + V.seeRows / 100 * 0.16
	end
	for _, l in lavaLines:GetChildren() do
		local base = l:GetAttribute("Base")
		if not base then
			base = l.BackgroundTransparency
			l:SetAttribute("Base", base)
		end
		l.BackgroundTransparency = 1 - (1 - base) * V.glow / 100
	end
	customImage.Visible = V.winBg and V.bgImage ~= ""
	customImage.Image = V.bgImage
	customImage.ImageTransparency = V.bgFade / 100
	for id2 in pins do
		F.drawPin(id2)
	end
	if current ~= "" then
		showTab(current)
	end
end
function F.applySidebar()
	local small = V.smallSide
	nav.Size = UDim2.fromOffset(small and 86 or 226, 543)
	for _, p in pages do
		p.tab.button.Size = UDim2.fromOffset(small and 58 or 198, 60)
		p.tab.label.Visible = not small
		p.holder.Position = UDim2.fromOffset(small and 112 or 252, 104)
		p.holder.Size = UDim2.fromOffset(small and 904 or 764, 534)
		p.stick.frame.Position = UDim2.fromOffset(small and 112 or 252, 100)
		p.stick.frame.Size = UDim2.fromOffset(small and 876 or 736, 46)
	end
end
local cursor = frame(gui, 0, 0, 40, 40)
cursor.ZIndex = 50
cursor.Visible = false
function F.applyCursor()
	wipeChildren(cursor)
	local active = V.customCursor and UserInputService.MouseEnabled
	cursor.Visible = active
	UserInputService.MouseIconEnabled = not active
	if not active then
		return
	end
	local s, color = V.cursorSize, Color3.fromHex(SWATCHES[V.cursorColor])
	local made = {}
	if V.cursorImage ~= "" then
		new("ImageLabel", { Size = UDim2.fromOffset(s * 1.5, s * 1.5), Image = V.cursorImage }, cursor)
	elseif V.cursorLook == "Dot" then
		local d = frame(cursor, -s / 4, -s / 4, s / 2, s / 2, "white")
		circle(d)
		made = { d }
	elseif V.cursorLook == "Cross" then
		made = { frame(cursor, -s / 2, -1, s, 2, "white"), frame(cursor, -1, -s / 2, 2, s, "white") }
	else
		made = { line(cursor, 0, 0, s * 0.3, s, 3, "white"), line(cursor, 0, 0, s, s * 0.3, 3, "white"), line(cursor, s * 0.3, s, s * 0.45, s * 0.45, 3, "white"), line(cursor, s, s * 0.3, s * 0.45, s * 0.45, 3, "white") }
	end
	for _, f in made do
		painted[f] = nil
		f.BackgroundColor3 = color
	end
end
function F.applyPopups()
	local spot = V.popupSpot
	local right, bottom = spot:find("Right") ~= nil, spot:find("Bottom") ~= nil
	popupList.AnchorPoint = Vector2.new(right and 1 or 0, bottom and 1 or 0)
	popupList.Position = UDim2.new(right and 1 or 0, right and -16 or 16, bottom and 1 or 0, bottom and -16 or 16)
	popupLayout.VerticalAlignment = bottom and Enum.VerticalAlignment.Bottom or Enum.VerticalAlignment.Top
end

-- Configs. Only values that differ from the default are written.
local LOOK = { "theme", "customAccent", "accentIndex", "font", "corners", "tabStyle", "outline", "glow", "seeMenu", "seeRows", "lavaCrack", "movingLava", "atmosphere", "ambience", "ambienceFade" }
local saved: { [string]: string } = {}
local loading = false
function F.pack(only: { string }?): string
	local out: any = { v = 1, s = {} }
	for _, c in controlList do
		local keep = c.check and c.kind ~= "input" and not (c.opt and c.opt.keep == false) and c.id ~= "savedConfig"
		if keep and c.value ~= c.default and (not only or table.find(only, c.id)) then
			out.s[c.id] = c.value
		end
	end
	if not only and V.savePins then
		out.p = pinOrder
	end
	return HttpService:JSONEncode(out)
end
function F.unpackCode(code: string, only: { string }?): boolean
	local ok, data = pcall(HttpService.JSONDecode, HttpService, code)
	if not ok or type(data) ~= "table" or type(data.s) ~= "table" then
		return false
	end
	loading = true
	for _, c in controlList do
		local skip = not c.check or c.kind == "input" or (c.opt and c.opt.keep == false) or c.id == "savedConfig" or (only and not table.find(only, c.id))
		if not skip then
			local v = data.s[c.id]
			if v == nil then
				v = c.default
			end
			if v ~= c.value then
				set(c.id, v)
			end
		end
	end
	if not only and type(data.p) == "table" then
		for _, id in table.clone(pinOrder) do
			togglePin(id)
		end
		for _, id in data.p do
			if type(id) == "string" and not pins[id] then
				togglePin(id)
			end
		end
	end
	loading = false
	return true
end
function F.configNames(): { string }
	local list = {}
	for name in saved do
		table.insert(list, name)
	end
	table.sort(list)
	return list
end
function F.resetIds(ids: { string })
	for _, id in ids do
		set(id, controls[id].default)
	end
end
local unload: () -> () = function() end
function F.myStats()
	local mins = math.floor((os.clock() - startedAt) / 60)
	dialog("My Stats", "Playing for " .. mins .. " min this session\nTests run: " .. runCount .. "\nTests caught: " .. caughtCount)
end

do
	local p = newPage("Settings", "settings")
	local a, b = section(p, "Theme & Color", 1), section(p, "HUD & Window", 2)
	Dropdown(a, "theme", "Theme", THEME_NAMES, "Ember", F.applyLook)
	Toggle(a, "customAccent", "Custom Accent", "Tap the square to change it", false, F.applyLook, { swatch = "accentIndex" })
	Toggle(b, "keybindHud", "Keybind HUD", "Turns on and shows shortcuts", false)
	Toggle(b, "quickBar", "Quick Bar", "Shows when the menu is closed", true)
	Dropdown(b, "quickOpens", "Quick Bar Opens", { "Open on Tap", "Nothing" }, "Open on Tap")
	Toggle(b, "dragQuick", "Drag Quick Bar", nil, true)
	Dropdown(b, "quickShows", "Quick Bar Shows", { "What's On", "Pinned Stats", "What's On, Pinned Stats" }, "What's On, Pinned Stats")
	Toggle(b, "statsBar", "Stats Bar", "Shows when the menu is closed", true)
	Dropdown(b, "statsShows", "Stats Bar Shows", { "Ping, FPS, Players", "Ping, FPS", "FPS" }, "Ping, FPS, Players")
	Slider(b, "barSize", "Bar Size", 50, 170, 100, "%", F.applyScale, 5)
	Action(b, "resetQuick", "Reset Quick Bar", nil, function()
		quick.Position = QUICK_POS
		F.resetIds({ "quickBar", "quickOpens", "dragQuick", "quickShows", "barSize" })
	end)
	local m = section(p, "Menu Settings", 1)
	Slider(m, "menuSize", "Menu Size", 50, 120, touchOnly and 105 or 80, "%", F.applyScale, 5)
	Slider(m, "fontSize", "Font Size", 70, 110, 90, "%", F.applyTexts, 5)
	Slider(m, "lowLagBelow", "Low Lag Below", 10, 60, 30, "fps", nil, 5)
	Dropdown(m, "lowLagMode", "Low Lag Mode", { "Auto", "On", "Off" }, "Auto")
	Toggle(m, "translate", "Translate Menu", "Main tabs and features", false, F.applyTexts)
	Dropdown(m, "language", "Language", { "Auto (Roblox)", "English", "Spanish", "Portuguese", "French", "German" }, "Auto (Roblox)", F.applyTexts)
	Toggle(m, "openOnJoin", "Open on Join", "Opens the menu when you join", true)
	Toggle(m, "clickSounds", "Click Sounds", nil, false)

	band(p)
	local ob, bs = section(p, "Open Button", 1), section(p, "Button Setup", 2)
	Toggle(ob, "mobileButton", "Mobile Button", "Phones always keep it", true)
	Dropdown(ob, "buttonMode", "Button Mode", { "Floating Button", "Locked Button" }, "Floating Button")
	Dropdown(ob, "menuKey", "Menu Key", { "RightShift", "RightControl", "Insert", "K", "M", "H" }, "RightShift")
	Slider(bs, "toggleSize", "Toggle Size", 30, 80, 45, "px", F.applyScale)
	Dropdown(bs, "showToggleOn", "Show Toggle On", { "Both", "Mobile", "PC" }, "Both")
	Action(bs, "resetToggle", "Reset Toggle", nil, function()
		openBtn.Position = UDim2.new(0, 24, 0.42, 0)
		F.resetIds({ "mobileButton", "buttonMode", "toggleSize", "showToggleOn" })
	end)

	band(p)
	local ml, bg = section(p, "Menu Look", 1), section(p, "Background", 2)
	Toggle(ml, "smallSide", "Small Side Bar", "Shows only the tab icons", false, F.applySidebar)
	Dropdown(ml, "font", "Font", { "Clean", "Builder", "Rounded", "Code" }, "Clean", F.applyTexts)
	Dropdown(ml, "corners", "Corners", { "Sharp", "Round", "Soft" }, "Sharp", F.applyLook)
	Dropdown(ml, "tabStyle", "Tab Style", { "Line", "Fill", "Plain" }, "Line", F.applyLook)
	Dropdown(ml, "outline", "Menu Outline", { "Rainbow", "Accent", "None" }, "Rainbow", F.applyLook)
	Slider(bg, "glow", "Glow", 0, 100, 100, "%", F.applyLook, 5)
	Slider(bg, "seeMenu", "See-Through Menu", 0, 80, 0, "%", F.applyLook, 5)
	Slider(bg, "seeRows", "See-Through Rows", 0, 100, 55, "%", F.applyLook, 5)
	Toggle(bg, "lavaCrack", "Lava Crack", "The glowing background", true, F.applyLook)
	Toggle(bg, "animations", "Animations", "Smooth moves when you tap", true)
	Toggle(bg, "movingLava", "Moving Lava", "Turn off for more FPS", true, F.applyLook)

	band(p)
	local po, ls = section(p, "Popups", 1), section(p, "Live Stats", 2)
	Dropdown(po, "popupSpot", "Popup Spot", { "Top Right", "Top Left", "Bottom Right", "Bottom Left" }, "Top Right", F.applyPopups)
	Dropdown(po, "popupTime", "Popup Time", { "Short", "Normal", "Long" }, "Normal")
	Slider(po, "popupSize", "Popup Size", 50, 170, 100, "%", F.applyScale, 5)
	Dropdown(ls, "statStyle", "Stat Style", { "Boxes", "Plain", "Off" }, "Boxes")
	Slider(ls, "statSize", "Stat Window Size", 50, 170, 100, "%", F.applyScale, 5)
	Toggle(ls, "lockStats", "Lock Stat Windows", "So they don't move by accident", false)

	local look = band(p, "Share Your Look")
	Input(look, "lookCode", "Look Code", "Paste look code", "")
	local l1: Sec, l2: Sec = { page = p, col = 1, info = { bottom = 0 } }, { page = p, col = 2, info = { bottom = 0 } }
	Action(l1, "useLook", "Use Look Code", nil, function()
		notify(F.unpackCode(V.lookCode, LOOK) and "Look loaded" or "That look code doesn't work")
	end)
	Action(l2, "showLook", "Show My Look Code", nil, function()
		dialog("Your look code", "Select the text and copy it.", F.pack(LOOK))
	end)
	Action(l1, "surprise", "Surprise Me", nil, function()
		for id, list in { theme = THEME_NAMES, corners = { "Sharp", "Round", "Soft" }, tabStyle = { "Line", "Fill", "Plain" }, outline = { "Rainbow", "Accent" }, atmosphere = ATMOS_NAMES } do
			set(id, list[math.random(#list)])
		end
	end)
	Action(l2, "resetLook", "Reset Look", nil, function()
		F.resetIds(LOOK)
	end)

	band(p)
	local cf, pb = section(p, "Configs", 1), section(p, "Pinned Buttons", 2)
	Input(cf, "configName", "Config Name", "Name", "default")
	Dropdown(cf, "savedConfig", "Saved Configs", F.configNames, "None")
	Action(cf, "saveConfig", "Save Config", "Saves until you leave the game", function()
		local name = V.configName ~= "" and V.configName or "default"
		saved[name] = F.pack()
		set("savedConfig", name)
		notify("Config saved", name)
	end)
	Action(cf, "loadConfig", "Load Config", "Loads saved settings", function()
		local code = saved[V.savedConfig]
		notify(code and F.unpackCode(code) and "Config loaded" or "Pick a saved config first")
	end)
	Action(cf, "deleteConfig", "Delete Config", "Removes selected config", function()
		saved[V.savedConfig] = nil
		set("savedConfig", "None")
	end)
	Action(cf, "refreshConfigs", "Refresh Configs", nil, function()
		notify("Saved configs", tostring(#F.configNames()))
	end)
	Action(cf, "exportConfig", "Export Config", "Shows a code you can keep", function()
		dialog("Your config code", "Copy it. To keep it for good, paste it into DEFAULT_CONFIG at the top of the script with Auto Load turned on.", F.pack())
	end)
	Toggle(cf, "autoLoad", "Auto Load Config", "Uses the code inside the script", false)
	Toggle(cf, "autoSave", "Auto Save Config", nil, false)
	Toggle(pb, "lockPins", "Lock Buttons", nil, true)
	Toggle(pb, "savePins", "Save Pinned Buttons", "Saves pins in your config", false)
	local function pinLook()
		for id in pins do
			F.drawPin(id)
		end
	end
	Dropdown(pb, "pinStyle", "Button Style", { "Card", "Circle" }, "Card", pinLook)
	Slider(pb, "pinSize", "Button Size", 35, 100, 58, "px", F.applyScale)
	Slider(pb, "pinRound", "Corner Round", 0, 30, 16, "px", pinLook)
	Slider(pb, "pinFade", "Button Fade", 0, 80, 20, "%", pinLook, 5)
	Toggle(pb, "pinGlow", "Button Glow", nil, true, pinLook)
	Slider(pb, "pinGlowSize", "Glow Strength", 0, 100, 100, "%", pinLook, 5)
	Action(pb, "resetPins", "Reset Buttons", nil, function()
		F.resetIds({ "lockPins", "pinStyle", "pinSize", "pinRound", "pinFade", "pinGlow", "pinGlowSize" })
		F.layoutPins()
	end)

	local im = band(p, "Import Config")
	Input(im, "importCode", "Import Config Code", "Paste config code", "")
	Action(im, "importConfig", "Import Config", "Loads settings from the code", function()
		notify(F.unpackCode(V.importCode) and "Config imported" or "That config code doesn't work")
	end)

	band(p)
	local cc, sa = section(p, "Custom Cursor", 1), section(p, "Screen Ambience", 2)
	Toggle(cc, "customCursor", "Custom Cursor", "PC only", false, F.applyCursor, { swatch = "cursorColor" })
	Dropdown(cc, "cursorLook", "Cursor Look", { "Sleek Pointer", "Dot", "Cross" }, "Sleek Pointer", F.applyCursor)
	Slider(cc, "cursorSize", "Cursor Size", 10, 48, 20, nil, F.applyCursor)
	Toggle(sa, "ambience", "Screen Ambience", nil, true, F.buildAmbience)
	Dropdown(sa, "atmosphere", "Atmosphere", ATMOS_NAMES, "Embers", F.buildAmbience)
	Slider(sa, "ambienceFade", "Ambience Fade", 0, 90, 35, "%", F.buildAmbience, 5)
	Toggle(sa, "onlyOpen", "Only When Open", nil, true)
	local wb, co = section(p, "Window Background", 1), section(p, "Community", 2)
	Toggle(wb, "winBg", "Window Background", "Uses your image below", false, F.applyLook)
	Slider(wb, "bgFade", "Background Fade", 0, 90, 30, "%", F.applyLook, 5)
	Action(co, "myStats", "My Stats", "Your play time and tests run", F.myStats)
	Action(co, "guide", "UI Guide", "Shows how to use the menu", function()
		dialog("How to use Emberline", "Drag the top bar to move the menu. Tap a pin to put that feature on your screen. Close the menu with X and open it with the E button or the menu key.")
	end)
	Action(co, "discord", "Discord Link", "Shows your own server link", function()
		if DISCORD_LINK == "" then
			notify("No link yet", "Add DISCORD_LINK at the top of the script")
		else
			dialog("Discord", "Select the link and copy it.", DISCORD_LINK)
		end
	end)

	local ci = band(p, "Custom Images")
	Input(ci, "cursorImage", "Cursor Image", "rbxassetid://", "", F.applyCursor)
	Input(ci, "bgImage", "Background Image", "rbxassetid://", "", F.applyLook)
	local e1: Sec, e2: Sec = { page = p, col = 1, info = { bottom = 0 } }, { page = p, col = 2, info = { bottom = 0 } }
	Action(e1, "resetAll", "Reset All", "Puts every setting back to normal", function()
		dialog("Reset everything?", "Turns off every feature and puts all settings back to normal.", nil, "Reset All", function()
			for _, c in controlList do
				if c.check and c.value ~= c.default and c.id ~= "savedConfig" and not (c.opt and c.opt.keep == false) then
					set(c.id, c.default)
				end
			end
		end)
	end)
	Action(e2, "confirmDemo", "Confirmation Prompt Demo", "Shows the confirmation window", function()
		dialog("Are you sure?", "This is only a demo. Nothing will happen.", nil, "Yes", function()
			notify("Nothing happened")
		end)
	end)
	Action(e1, "unload", "Unload Menu", "Turns everything off and closes", function()
		dialog("Unload Emberline?", "Everything turns off. It comes back when you rejoin.", nil, "Unload", function()
			unload()
		end)
	end)
end

-- ---------- top bar ----------
do
	local function searchFor(q: string): { any }
		local out = {}
		q = q:lower()
		for _, c in controlList do
			if #out < 30 and c.kind ~= "swatch" and (q == "" or c.label:lower():find(q, 1, true)) then
				table.insert(out, { label = c.label, sub = c.page.name, fn = function()
					showTab(c.page.name)
					c.page.frame.CanvasPosition = Vector2.new(0, math.max(0, c.y - 60) * winScale.Scale)
				end })
			end
		end
		return out
	end
	local actions = {
		{ "user-round", F.myStats },
		{ "bell", function()
			local items = {}
			for i, h in history do
				if i <= 8 then
					table.insert(items, { label = h[1], sub = h[2] })
				end
			end
			table.insert(items, { label = #history > 0 and "Clear All" or "Nothing yet", fn = function()
				table.clear(history)
			end })
			menuList("Notifications", 520, 80, 400, items)
		end },
		{ "globe", function()
			local age = os.time() - (access:GetAttribute("Started") or os.time())
			menuList("Server", 560, 80, 400, {
				{ label = "Players", sub = #Players:GetPlayers() .. " of " .. Players.MaxPlayers },
				{ label = "Ping", sub = math.floor(me:GetNetworkPing() * 1000 + 0.5) .. " ms" },
				{ label = "Server Age", sub = math.floor(age / 3600) .. "h " .. math.floor(age / 60) % 60 .. "m" },
				{ label = "Rejoin Server", sub = "Leaves and joins again", fn = function()
					if RunService:IsStudio() then
						notify("Rejoin doesn't work in Studio")
						return
					end
					local ok = pcall(game:GetService("TeleportService").Teleport, game:GetService("TeleportService"), game.PlaceId, me)
					if not ok then
						notify("Couldn't rejoin", "Try again in a moment")
					end
				end },
			})
		end },
		{ "languages", function()
			local items = {}
			for _, name in { "Auto (Roblox)", "English", "Spanish", "Portuguese", "French", "German" } do
				table.insert(items, { label = name, selected = V.translate and V.language == name or (not V.translate and name == "English"), fn = function()
					set("language", name)
					set("translate", name ~= "English")
				end })
			end
			menuList("Language", 640, 80, 320, items)
		end },
		{ "search", function()
			menuList("Search", 560, 80, 440, searchFor(""), searchFor)
		end },
		{ "minus", function()
			setOpen(false)
		end },
		{ "x", function()
			setOpen(false)
		end },
	}
	for i, a in actions do
		local b = button(header, 1032 - 24 - (#actions - i + 1) * 58 + 8, 22, 50, 50, a[2] :: any)
		b.BackgroundTransparency = 0.35
		paint(b, "BackgroundColor3", i == 1 and "sel" or "box")
		round(b, 3)
		stroke(b, "edge", 1)
		if i == 1 then
			task.spawn(function()
				local ok, img = pcall(Players.GetUserThumbnailAsync, Players, me.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size100x100)
				if ok and alive then
					new("ImageLabel", { Size = UDim2.fromScale(1, 1), Image = img }, b)
				else
					icon(b, "user-round", 11, 11, 28)
				end
			end)
		else
			icon(b, a[1] :: string, 12, 12, 26)
		end
	end
	local only = button(nav, 8, 479, 0, 56, function()
		set("smallSide", not V.smallSide)
	end)
	only.Size = UDim2.new(1, -16, 0, 56)
	icon(only, "panel-left", 19, 12, 32, "dim")
	local l = text(only, "Icons Only", 62, 0, 140, 56, 17, "dim", true)
	controls.smallSide.fn = function()
		F.applySidebar()
		l.Visible = not V.smallSide
	end
end

-- ---------- opening and closing ----------
setOpen = function(v: boolean)
	isOpen = v
	closePopover()
	win.Visible = v
	if v then
		F.applyScale()
		local target = winScale.Scale
		winScale.Scale = target * 0.96
		tween(winScale, 0.25, { Scale = target })
	end
	F.refreshHud()
end
openBtn.Activated:Connect(function()
	if not openMoved() then
		setOpen(not isOpen)
	end
end)

local queued = false
onChange = function(c: any)
	if pins[c.id] then
		F.drawPin(c.id)
	end
	-- Many settings can change at once, so refresh once at the end.
	if not queued then
		queued = true
		task.defer(function()
			queued = false
			if not alive then
				return
			end
			F.refreshHud()
			if V.autoSave and not loading then
				saved[V.configName ~= "" and V.configName or "default"] = F.pack()
			end
		end)
	end
end

-- ---------- running loops ----------
do
on(UserInputService.InputBegan, function(input: InputObject, typed: boolean)
	if typed or UserInputService:GetFocusedTextBox() then
		return
	end
	local key = input.KeyCode.Name
	if key == V.menuKey then
		setOpen(not isOpen)
	elseif key == "LeftControl" then
		vertical.down = true
	elseif V.keybindHud then
		for _, k in KEYS do
			if k[2] and k[3] == key then
				set(k[2] :: string, not V[k[2] :: string])
			end
		end
	end
end)
on(UserInputService.InputEnded, function(input: InputObject)
	if input.KeyCode == Enum.KeyCode.LeftControl then
		vertical.down = false
	end
end)
on(UserInputService.JumpRequest, function()
	local _, hum = body()
	if V.infJump and hum and not flying then
		hum:ChangeState(Enum.HumanoidStateType.Jumping)
	end
end)
function F.tapAt(pos: Vector2)
	local cam = workspace.CurrentCamera
	local char, _, root = body()
	if not V.tapTp or not cam or not root or not char then
		return
	end
	local ray = cam:ViewportPointToRay(pos.X, pos.Y)
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { char }
	local hit = workspace:Raycast(ray.Origin, ray.Direction * 2000, params)
	if hit then
		F.travel(CFrame.new(hit.Position + Vector3.new(0, 3.5, 0)) * root.CFrame.Rotation)
	end
end
on(UserInputService.TouchTapInWorld, function(pos: Vector2, typed: boolean)
	if not typed then
		local inset = game:GetService("GuiService"):GetGuiInset()
		F.tapAt(pos + inset)
	end
end)
on(UserInputService.InputBegan, function(input: InputObject, typed: boolean)
	if not typed and input.UserInputType == Enum.UserInputType.MouseButton1 then
		F.tapAt(UserInputService:GetMouseLocation())
	end
end)
on(RunService.Stepped, F.clipStep)

local clock, slow = 0, 0
on(RunService.Heartbeat, function(dt: number)
	clock += dt
	slow += dt
	local _, hum, root = body()
	local cam = workspace.CurrentCamera
	if flying and hum and root and cam and flying.move.Parent then
		-- MoveDirection covers the thumbstick, WASD and gamepads. Tilt it with the camera.
		local look, right = cam.CFrame.LookVector, cam.CFrame.RightVector
		local flat = Vector3.new(look.X, 0, look.Z)
		flat = if flat.Magnitude > 0.01 then flat.Unit else Vector3.zAxis
		local dir = look * hum.MoveDirection:Dot(flat) + right * hum.MoveDirection:Dot(right)
		local up = (vertical.up or UserInputService:IsKeyDown(Enum.KeyCode.Space)) and 1 or 0
		local down = vertical.down and 1 or 0
		flying.move.VectorVelocity = (dir + Vector3.yAxis * (up - down)) * V.flySpeed
		flying.turn.CFrame = CFrame.lookAlong(Vector3.zero, flat)
		flying.turn.Enabled = not V.spin
	end
	if V.orbit and root then
		for i, h in held do
			local a = clock * V.orbitSpeed / 2 + i / math.max(1, #held) * math.pi * 2
			h.align.Position = root.Position + Vector3.new(math.cos(a) * V.orbitRadius, V.orbitHeight, math.sin(a) * V.orbitRadius)
		end
	end
	if V.orbitPlayer and root and not busy then
		local target = F.rootOf(V.orbitTarget)
		if target then
			local a = clock * V.orbitSpeed / 2
			local pos = target.Position + Vector3.new(math.cos(a), 0, math.sin(a)) * V.orbitRadius
			root.CFrame = CFrame.lookAt(pos, target.Position)
			root.AssemblyLinearVelocity = Vector3.zero
		end
	end
	if slow > 0.4 then
		slow = 0
		F.refreshHud()
		if root and V.orbit then
			F.grabParts(root)
		end
		if V.highlights or V.names or V.distances or next(marks) then
			F.updateMarks()
		end
	end
end)
on(RunService.RenderStepped, function(dt: number)
	fps += (1 / math.max(dt, 0.001) - fps) * 0.05
	if cursor.Visible then
		local m = UserInputService:GetMouseLocation() - gui.AbsolutePosition - game:GetService("GuiService"):GetGuiInset()
		cursor.Position = UDim2.fromOffset(m.X, m.Y)
	end
	local moving = isOpen and V.movingLava and V.lavaCrack and not F.lowLag()
	for _, s in sparks do
		s.f.Visible = moving
		if moving then
			s.y -= s.v * dt
			if s.y < 0 then
				s.x, s.y = 600 + math.random() * 420, 640
			end
			s.f.Position = UDim2.fromOffset(s.x + math.sin(s.y / 40) * 8, s.y)
		end
	end
	if moving and lavaLines.Visible then
		for _, q in pulses do
			q[1].BackgroundTransparency = 1 - (1 - q[2]) * V.glow / 100 * (0.82 + 0.18 * math.sin(clock * 2 + q[3] * 0.35))
		end
	end
	if ambience.Visible then
		local a, size = ATMOS[V.atmosphere], ambience.AbsoluteSize
		for _, k in flakes do
			k.x = (k.x + a.vx * k.k * dt / math.max(1, size.X)) % 1
			k.y = (k.y + a.vy * k.k * dt / math.max(1, size.Y)) % 1
			k.f.Position = UDim2.fromScale(k.x, k.y)
			if k.spin ~= 0 then
				k.f.Rotation += k.spin * dt
			end
		end
	end
end)

on(me.CharacterAdded, function(char: Model)
	-- The old movers went with the old body, so set everything up again.
	F.stopFly()
	F.dropHeld()
	table.clear(solid)
	headWas = nil
	busy = false
	char:WaitForChild("Humanoid", 10)
	char:WaitForChild("HumanoidRootPart", 10)
	char:WaitForChild("Head", 10)
	task.wait(0.2)
	if not alive then
		return
	end
	if V.walkSpeed ~= controls.walkSpeed.default or V.jumpPower ~= controls.jumpPower.default then
		F.applyMovement()
	end
	if V.fly then
		F.startFly()
	end
	F.applySpin()
	F.applyFloat()
	F.applyHead()
end)
on(gui:GetPropertyChangedSignal("AbsoluteSize"), F.applyScale)
end

unload = function()
	alive = false
	for _, c in controlList do
		if c.check and c.page.name ~= "Settings" and c.value ~= c.default and not (c.opt and c.opt.keep == false) then
			set(c.id, c.default)
		end
	end
	F.stopFly()
	F.stopClip()
	F.dropHeld()
	UserInputService.MouseIconEnabled = true
	for p in marks do
		F.clearMark(p)
	end
	for _, c in conns do
		c:Disconnect()
	end
	gui:Destroy()
end

-- ---------- start ----------
F.applyTexts()
F.applySidebar()
F.applyPopups()
F.buildAmbience()
showTab("Player")
F.applyScale()
F.applyLook()
if DEFAULT_CONFIG ~= "" then
	local ok, data = pcall(HttpService.JSONDecode, HttpService, DEFAULT_CONFIG)
	if ok and type(data) == "table" and type(data.s) == "table" and data.s.autoLoad == true then
		F.unpackCode(DEFAULT_CONFIG)
	end
end
setOpen(V.openOnJoin)
