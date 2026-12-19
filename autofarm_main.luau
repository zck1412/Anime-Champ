local a=game:GetService'Players'local b=game:GetService'TweenService'local c=
game:GetService'ReplicatedStorage'local d=game:GetService'UserInputService'local
e=game:GetService'VirtualInputManager'local f=game:GetService'CollectionService'
local h=game:GetService'TeleportService'local i=game:GetService'HttpService'do
local j=c:FindFirstChild'Config'if not(j and j:FindFirstChild'RaidRun')then
return end end do local j=(getgenv and getgenv())or _G local k=j.__ZCK_ACX_GATE
j.__ZCK_ACX_GATE=nil local function gateHash(l,m)local n='ZCK#ACX:'..tostring(l)
..':'..tostring(m)..':39946'local o=2166136261 for p=1,#n do o=bit32.bxor(o,
string.byte(n,p))o=(o*16777619)%4294967296 end return o end local l=type(k)==
'table'and type(k.ts)=='number'and type(k.nonce)=='string'and math.abs(os.time()
-k.ts)<=120 and k.sig==gateHash(k.ts,k.nonce)if not l then if j.
__ZCK_ACX_REDIRECTING then return end j.__ZCK_ACX_REDIRECTING=true warn
[[[Zck Hub] Direct execution of autofarm_main is disabled. Redirecting to Key System loader...]]
local m if type(isfile)=='function'and type(readfile)=='function'and isfile
'ACXStudio/loader.luau'then local n,o=pcall(readfile,'ACXStudio/loader.luau')if
n and type(o)=='string'and#o>100 then m=o end end if not m then local n,o=pcall(
function()return game:HttpGet
[[https://raw.githubusercontent.com/zck1412/Anime-Champ/refs/heads/main/loader.luau]]
end)if n and type(o)=='string'and#o>100 then m=o end end if m then local n=
loadstring(m)if n then pcall(n)end end j.__ZCK_ACX_REDIRECTING=nil return end
end local j=a.LocalPlayer local k=j:WaitForChild'PlayerGui'local l=
'PotassiumAutoFarmUI'do local m=(getgenv and getgenv())or _G if type(m.
__ACX_SHUTDOWN)=='function'then pcall(m.__ACX_SHUTDOWN)end end do local m,n=
pcall(function()return gethui and gethui()end)for o,p in ipairs{k,m and n or nil
}do if p then local q=p:FindFirstChild(l)if q then q:Destroy()end end end end
local m do local n=(type(identifyexecutor)=='function'and tostring(
identifyexecutor()):lower():find'xeno'~=nil)local o=false m=function(p)if not p
or o then return nil end local q=getthreadidentity or getidentity or(syn and syn
.get_thread_identity)local r=setthreadidentity or setidentity or(syn and syn.
set_thread_identity)if n and type(r)=='function'then local s,t=pcall(q)pcall(r,2
)local u,v=pcall(require,p)if s and type(t)=='number'then pcall(r,t)end if u and
v~=nil then return v end o=true return nil end local s,t=pcall(require,p)if s
and t~=nil then return t end if type(r)=='function'then local u,v=pcall(q)pcall(
r,2)local w,x=pcall(require,p)if u and type(v)=='number'then pcall(r,v)end if w
and x~=nil then return x end end if type(t)=='string'and t:find
'non%-RobloxScript'then o=true end return nil end end local n,o,p=c:
FindFirstChild'Shared',c:FindFirstChild'Config',c:FindFirstChild'Client'local q=
p and p:FindFirstChild'services'local r=m(q and q:FindFirstChild
'ClientDataService')local s=m(q and q:FindFirstChild
'ClientChampionAbilityService')local t=m(q and q:FindFirstChild
'ClientHubWarpService')local u=m(q and q:FindFirstChild'ClientLobbyService')
local v=m(q and q:FindFirstChild'ClientMatchResultsService')local w=m(n and n:
FindFirstChild'TraitDefs')local x=m(n and n:FindFirstChild'CharacterDefs')local
y=m(n and n:FindFirstChild'ItemDefs')local z=m(n and n:FindFirstChild
'BannerRules')local A=m(n and n:FindFirstChild'ChampionRanking')m(n and n:
FindFirstChild'ChampionLevelCap')local B=m(n and n:FindFirstChild'HubWarp')local
C=m(n and n:FindFirstChild'ChestClaimants')local D=m(n and n:FindFirstChild
'QuestLogic')local E=m(o and o:FindFirstChild'BannerConfig')local F=m(o and o:
FindFirstChild'RarityConfig')local G=m(o and o:FindFirstChild'LevelConfig')local
H=m(o and o:FindFirstChild'EquipSlotsConfig')local I=m(o and o:FindFirstChild
'Quests')local J=m(o and o:FindFirstChild'MerchantCatalog')local K=m(o and o:
FindFirstChild'RaidRun')local L=m(o and o:FindFirstChild'Missions')local M=m(o
and o:FindFirstChild'OverworldMode')local N={world=m(n and n:FindFirstChild'ecs'
and n.ecs:FindFirstChild'world'),Components=m(n and n:FindFirstChild'Components'
),TeamUtils=m(n and n:FindFirstChild'utils'and n.utils:FindFirstChild'TeamUtils'
),Packs=m(n and n:FindFirstChild'combat'and n.combat:FindFirstChild'Packs'),
replicator=m(p and p:FindFirstChild'replicator'),HostileFocus=m(p and p:
FindFirstChild'HostileFocus')}local function getLocalPlayerEcsEntity()if not N.
world or not N.Components or not N.Components.Player then return nil end for O,P
in N.world:query(N.Components.Player):iter()do if P==j then return O end end
return nil end local function scanEcsUnits()local O=N.scanCache if O and(os.
clock()-N.scanAt)<0.1 then return O[1],O[2],O[3],O[4]end local P,Q,R,S={},{},{},
{}if not N.world or not N.Components or not N.Components.CharacterModel or not N
.Components.Team then return P,Q,R,S end local T=getLocalPlayerEcsEntity()for U,
V in N.world:query(N.Components.CharacterModel):with(N.Components.Team):iter()do
local W=N.Components.Sealed and N.world:has(U,N.Components.Sealed)local X=N.
Components.Targetable and N.world:has(U,N.Components.Targetable)local Y=T and N.
TeamUtils and N.TeamUtils.areEntitiesHostile and N.TeamUtils.areEntitiesHostile(
T,U)if Y then if X and not W then P[V]=U if N.Packs and N.Packs.packOf then R[V]
=N.Packs.packOf(U)end else S[V]=true end else Q[V]=U end end if T then N.
scanCache,N.scanAt={P,Q,R,S},os.clock()end return P,Q,R,S end local O={}if x and
x.ids then local P,Q=pcall(x.ids)if P and type(Q)=='table'then for R,S in
ipairs(Q)do O[S]=true local T,U=pcall(x.get,S)if T and type(U)=='table'and U.
shinyModel then O[U.shinyModel]=true end end end end local function 
isChampionModel(P)if not P then return false end local Q,R=scanEcsUnits()if Q[P]
then return false end if R[P]then return true end return O[P.Name]==true end
local function getDataSnapshot()if r and r.GetStore then local P,Q=pcall(r.
GetStore)if P and Q then local R,S=pcall(function()return Q:get()end)if R and S
then return S end end end if type(getgc)=='function'then for P,Q in ipairs(
getgc(true))do if type(Q)=='table'and type(rawget(Q,'Champions'))=='table'and
type(rawget(Q,'Items'))=='table'and rawget(Q,'EquippedChampions')~=nil then
return Q end end end return nil end local function getDefaultBoonPriority()local
P={}if K and K.getBoonIds then local Q,R=pcall(K.getBoonIds)if Q and type(R)==
'table'then for S,T in ipairs(R)do table.insert(P,T)end end end if#P==0 then P={
'second_wind','giant_slayer','showdown','grievous_wounds','double_dose',
'no_respite','killer_instinct','mend','overload','quickcast','elemental_fury',
'hold_the_line','shatter','deadeye','finisher','behind_the_shield','triage'}end
return P end local P={RANGE={{label='Unlimited',value=0},{label='Nearest 50',
value=50},{label='Nearest 100',value=100},{label='Nearest 250',value=250},{label
='Nearest 500',value=500}},MOVE={{label='Tween (Smooth)',value='Tween'},{label=
'Instant TP',value='Instant'}},SPEED={{label='Slow (45)',value=45},{label=
'Normal (90)',value=90},{label='Fast (140)',value=140},{label='Turbo (220)',
value=220}},ABILITY_INTERVAL={{label='250 ms',value=0.25},{label='500 ms',value=
0.5},{label='1.0 s',value=1},{label='1.5 s',value=1.5},{label='2.0 s',value=2},{
label='3.0 s',value=3},{label='5.0 s',value=5}},PULL_COUNT={{label='1x Pull',
value=1},{label='5x Pull',value=5},{label='10x Pull',value=10},{label='15x Pull'
,value=15},{label='20x Pull',value=20},{label='25x Pull',value=25},{label=
'30x Pull',value=30},{label='40x Pull',value=40},{label='50x Pull',value=50}},
PULL_DELAY={{label='100 ms (Max)',value=0.1},{label='200 ms',value=0.2},{label=
'350 ms',value=0.35},{label='600 ms',value=0.6}},BOOSTER={{label='None',value=
'none'},{label='Luck Booster',value='luck_booster'},{label='Super Luck Booster',
value='super_luck_booster'},{label='Ultra Luck Booster',value=
'ultra_luck_booster'}},TRAIT_SLOT={{label='Slot 1 Only',value=1},{label=
'Slot 2 Only',value=2},{label='Both Slots (1 & 2)',value=0}},TRAIT_POOL={{label=
'Normal (Trait Tokens)',value='normal'},{label='Holiday (Holiday Tokens)',value=
'holiday'}},TOKEN_RESERVE={{label='No Reserve (0)',value=0},{label='Reserve 10',
value=10},{label='Reserve 25',value=25},{label='Reserve 50',value=50},{label=
'Reserve 100',value=100}},TP_CATEGORY={{label='Worlds',value='Worlds'},{label=
'Champion City Hub',value='Hub'},{label='NPCs',value='NPCs'},{label='Boss Gates'
,value='BossGates'},{label='Banners',value='Banners'},{label='Merchants',value=
'Merchants'},{label='Machines',value='Machines'}},MERCHANT_CURRENCY={{label=
'Gold Merchant (Gold)',value='GoldMerchant'},{label=
'Raid Merchant (Raid Medals)',value='RaidMerchant'},{label=
'Tower Merchant (Tower Coins)',value='TowerMerchant'},{label=
'Candy Cane Merchant',value='CandyCaneMerchant'},{label='Defense Merchant',value
='DefenseMerchant'},{label='Shard Merchant',value='ShardMerchant'}},TOWER_TYPE={
{label='Infinite Tower',value='infinite'},{label='Elemental Tower',value=
'elemental'}},STAT_GRADE={{label='A or Better',value='A'},{label='S or Better',
value='S'},{label='SS or Better (3*+)',value='SS'},{label='SSS Only (3*+)',value
='SSS'}},STAT_NAMES={{label='Strength',value='strength'},{label='Spirit',value=
'spirit'},{label='Vitality',value='vitality'}},REWARD_SOURCE={{label=
'Daily Bonus',value='daily_bonus'},{label='Holiday Calendar',value=
'holiday_calendar'},{label='Milestones',value='milestones'},{label='Season Pass'
,value='season_pass'},{label='Countdown Pack',value='countdown_pack'},{label=
'Free Store Claims',value='free_store'},{label='Discoveries',value='discoveries'
},{label='Optional Gifts (Removes F2P)',value='gifts'}},AFTER_MATCH_VOTE={{label
='Retry',value='retry'},{label='Next',value='next'},{label='Return to Lobby',
value='lobby'}},RETURN_SERVER_MODE={{label='Lobby (Normal)',value='lobby'},{
label='Emptiest Public Server',value='emptiest'},{label=
'Previous Server Before Run',value='previous'},{label='Saved Private Server',
value='saved'}},UI_SCALE={{label='Auto (Fit Screen)',value=0},{label='50%',value
=0.5},{label='65%',value=0.65},{label='75%',value=0.75},{label='85%',value=0.85}
,{label='100% (Default)',value=1},{label='115%',value=1.15},{label='125%',value=
1.25}},SLOT_KEYCODES={Enum.KeyCode.One,Enum.KeyCode.Two,Enum.KeyCode.Three,Enum.
KeyCode.Four,Enum.KeyCode.Five,Enum.KeyCode.Six,Enum.KeyCode.Seven,Enum.KeyCode.
Eight,Enum.KeyCode.Nine,Enum.KeyCode.Zero},FALLBACK_RAIDS={{label='Marines',
value='marines'},{label='Ant Hive',value='ant_hive'},{label='Fire Clan',value=
'fire_clan'},{label='Curse City',value='curse_city'},{label='Holiday Raid',value
='christmas'}},FALLBACK_BANNERS={{id='alien',name='First King'},{id='pirate',
name='Fire Devil'},{id='ninja',name='Wood Sage'},{id='city',name='Solo Hunter'},
{id='ant',name='Special Grade'}},FALLBACK_MISSIONS={{label=
'Save the Scout [alien]',value='alien_rescue'},{label=
'Corner the General [alien]',value='alien_corner'},{label=
'The Stockade Keys [pirate]',value='pirate_lieutenant'},{label=
'Jailbreak [pirate]',value='pirate_jailbreak'},{label='The Dig [pirate]',value=
'pirate_cove'},{label='The Sealed Spire [ninja]',value='ninja_spire'},{label=
'Put Out the Fires [ninja]',value='ninja_fire_clan'},{label=
'Thunder Road [ninja]',value='ninja_lightning_clan'},{label=
'Into the Dunes [ninja]',value='ninja_sand_clan'},{label=
'The Water Hideout [ninja]',value='ninja_water_clan'},{label=
'Deeper Dig [ninja]',value='pirate_deeper_dig'},{label='The Quiet Veil [city]',
value='city_quiet_veil'},{label='The Deep Veil [city]',value='city_deep_veil'},{
label='The Chase [city]',value='city_veil_chase'},{label=
'Lesson: The Chant [city]',value='city_drill_chant'},{label=
'Lesson: The Wall [city]',value='city_drill_wall'},{label=
'Lesson: The Nest [city]',value='city_nest'},{label='The Exam [city]',value=
'city_exam'},{label='Deeper Still [city]',value='pirate_deeper_still'},{label=
'The Bottom [city]',value='pirate_the_bottom'},{label='Scout the Palace [ant]',
value='ant_scout'},{label='The First Rift [ant]',value='ant_first_rift'},{label=
'The Second Rift [ant]',value='ant_second_rift'},{label='The Last Rift [ant]',
value='ant_last_rift'}},FALLBACK_TRAITS={{label='Accurate I [Rare]',value=
'Accurate1'},{label='Accurate II [Epic]',value='Accurate2'},{label=
'Accurate III [Legendary]',value='Accurate3'},{label='Agile I [Rare]',value=
'Agile1'},{label='Agile II [Epic]',value='Agile2'},{label=
'Agile III [Legendary]',value='Agile3'},{label='Barbed [Legendary]',value=
'Barbed'},{label='Boxer [Mythic]',value='Boxer'},{label='Champion [Secret]',
value='Champion'},{label='Commander [Mythic]',value='Commander'},{label=
'Concussive [Legendary]',value='Concussive'},{label='Crimson Demon [Mythic]',
value='CrimsonDemon'},{label='Deadeye [Mythic]',value='Deadeye'},{label=
'Draconic [Mythic]',value='Draconic'},{label='Executioner [Legendary]',value=
'Executioner'},{label='Genius I [Rare]',value='Genius1'},{label=
'Genius II [Epic]',value='Genius2'},{label='Genius III [Legendary]',value=
'Genius3'},{label='Giant [Mythic]',value='Giant'},{label='Honoured One [Secret]'
,value='HonouredOne'},{label='Lightspeed [Secret]',value='Lightspeed'},{label=
'Lucky [Mythic]',value='Lucky'},{label='Rich I [Rare]',value='Rich1'},{label=
'Rich II [Epic]',value='Rich2'},{label='Rich III [Legendary]',value='Rich3'},{
label='Searing [Legendary]',value='Searing'},{label='Sorcerer I [Rare]',value=
'Sorcerer1'},{label='Sorcerer II [Epic]',value='Sorcerer2'},{label=
'Sorcerer III [Legendary]',value='Sorcerer3'},{label='Strong I [Rare]',value=
'Strong1'},{label='Strong II [Epic]',value='Strong2'},{label=
'Strong III [Legendary]',value='Strong3'},{label='Supporter [Legendary]',value=
'Supporter'},{label='Tactical [Legendary]',value='Tactical'},{label=
'Taunt [Legendary]',value='Taunt'},{label='Tough I [Rare]',value='Tough1'},{
label='Tough II [Epic]',value='Tough2'},{label='Tough III [Legendary]',value=
'Tough3'}}}local Q={running=true,activeTab='Farm',farmSubTab='Combat',
raidsSubTab='Raid',autoFarm=false,autoClick=true,autoAbilities=false,autoDefense
=false,abilitySlots={[1]=true,[2]=true,[3]=true,[4]=true,[5]=true,[6]=true,[7]=
false,[8]=false,[9]=false,[10]=false},smartCastEnabled=false,shieldBreakSlots={[
1]=true,[2]=false,[3]=false,[4]=false,[5]=false,[6]=false,[7]=false,[8]=false,[9
]=false,[10]=false},shieldBrokenSlots={[1]=true,[2]=true,[3]=true,[4]=true,[5]=
true,[6]=true,[7]=false,[8]=false,[9]=false,[10]=false},smartBudgetCast=false,
smartBudgetBasicHits=2,pendingSkillDmg=nil,questPriority=false,
prioritizeOverworldBoss=true,prioritizeGemCamps=false,hopForMiniBoss=false,
lastServerHop=0,scriptLoadedAt=os.clock(),visitedHopServers={},moveMode='Tween',
autoWorldTravel=true,autoRetreatOnStop=true,farmWorld='Current',maxRange=0,
tweenSpeed=90,offsetZ=6,offsetY=0,engageRange=18,abilityInterval=1,
lastAbilityTime=0,lastTravelAttempt=0,selectedEnemies={},activeTween=nil,
currentTarget=nil,clickedTarget=nil,autoOpenChests=false,openKeyChests=false,
lastChestCheck=0,autoGetQuests=false,fullAutoQuest=false,includeDailyQuests=
false,includeWeeklyQuests=true,includeStageQuests=false,autoClaimFinishedQuests=
true,autoNpcTravel=true,questMap='Current',selectedQuestlines={},
questCheckInterval=12,lastQuestCheck=0,lastClaimQuestCheck=0,isDoingQuestAction=
false,autoBoss=false,bossWorld='Current',autoRepairGate=true,autoChallengeBoss=
true,autoOpenChest=true,bossCooldownEnd=0,isDoingBossRun=false,tpCategory=
'Worlds',autoBuyMerchants=false,selectedMerchants={GoldMerchant=false,
RaidMerchant=false,TowerMerchant=false},selectedMerchantItems={},
merchantItemQtys={},lastMerchantCheck=0,autoClaimRewards=false,
autoChristmasGifts=false,lastChristmasGiftCheck=0,christmasGiftArea=nil,
rewardSources={daily_bonus=true,holiday_calendar=true,milestones=true,
season_pass=true,countdown_pack=true,free_store=true,discoveries=true,gifts=
false},lastRewardCheck=0,autoSummon=false,summonBanner='alien',summonCount=10,
summonBooster='none',summonDelay=0.1,skipAnimation=true,stopSummonTargets={},
autoLockHigh=true,autoDismantle=false,dismantleRarities={Common=true,Rare=true},
lastSummonTime=0,autoTraitReroll=false,traitUnitUid=nil,traitSlot=1,traitPool=
'normal',targetTraits={},traitSafetyGuard=true,traitMinTokens=0,lastTraitTime=0,
unitSelectedUid=nil,unitFeedFruit='auto',unitBulkRarities={Common=true,Rare=true
},unitShinyGuard=true,autoStatReroll=false,statLocks={},statTargetGrade='S',
lastStatTime=0,autoEquipBestBase=false,lastEquipCheck=0,autoRaid=false,
raidBaseId='marines',raidTier=1,raidAutoStart=true,raidAutoEngage=true,
raidSafeWeepingBud=false,lastBudRetreatAt=0,raidChestSwapTeam=false,
raidLootTeamSlot=2,_raidPrevTeamSlot=nil,raidPriority={},raidSelectedMaps={},
raidNoOfferedMatch=false,autoVoteBoons=true,autoReadyNextStage=true,boonPriority
=getDefaultBoonPriority(),lastRaidAction=0,lastIntermissionVoted='',
raidCooldownEnd=0,raidCooldownUnixEnd=0,raidWaitFallbackFarm=true,raidWaitWarped
=false,taskPriority={'autoRaid','autoStage','autoTower','autoBoss',
'fullAutoQuest','autoFarm'},TASK_META={autoRaid='Auto Raid',autoStage=
'Raid(Quest)',autoTower='Auto Tower',autoBoss='Auto Overworld Boss',
fullAutoQuest='Full Auto Quest',autoFarm='Auto Farm'},autoTower=false,towerId=
'infinite',towerAutoStart=true,towerAutoEngage=true,towerAutoClaim=true,
pendingTowerResult=nil,lastTowerAction=0,autoStage=false,stageMissionId=
'alien_rescue',stageAutoStart=true,stageAutoEngage=true,autoSkipCutscenes=true,
afterMatchVote='retry',lastCutsceneSkip=0,returnServerMode='lobby',
savedServerPlaceId=0,savedServerJobId='',savedServerIsPrivate=false,
preRunPlaceId=0,preRunJobId='',preRunIsPrivate=false,pendingPostRunReturn=false,
autoReturnPostRun=true,lastReturnAttempt=0,customReturnPending=false,
customReturnAttemptAt=0,customReturnFailed=false,customReturnFailedAt=0,
autoExecuteOnTeleport=false,queuedTeleportHook=false,antiAfk=true,connections={}
,configSubTab='General',uiScale=0,afkBlackScreen=false,afkSessionSeconds=0,
afkEarnedGems=0,afkEarnedGold=0,afkEarnedMedals=0,afkLastGems=nil,afkLastGold=
nil,afkLastMedals=nil,afkLastTickAt=0,afkLastSaveAt=0,afkHiddenGuis={},
webhookEnabled=false,webhookRaidDrops=true,webhookUrl='',webhookInterval=300,
lastWebhookUnix=0,webhookSending=false,webhookLastStatus='Ready',raidRunDrops={}
,raidSessionDrops={}}local R,S='ACXStudio','ACXStudio/config.json'local T={
'activeTab','farmSubTab','raidsSubTab','configSubTab','uiScale','autoFarm',
'autoClick','autoAbilities','abilitySlots','smartCastEnabled','shieldBreakSlots'
,'shieldBrokenSlots','smartBudgetCast','smartBudgetBasicHits','questPriority',
'prioritizeOverworldBoss','prioritizeGemCamps','hopForMiniBoss','moveMode',
'autoWorldTravel','autoRetreatOnStop','farmWorld','maxRange','tweenSpeed',
'abilityInterval','selectedEnemies','autoOpenChests','openKeyChests',
'autoGetQuests','fullAutoQuest','includeDailyQuests','includeWeeklyQuests',
'includeStageQuests','autoClaimFinishedQuests','autoNpcTravel','questMap',
'selectedQuestlines','autoBoss','bossWorld','autoRepairGate','autoChallengeBoss'
,'autoOpenChest','selectedMerchants','selectedMerchantItems','merchantItemQtys',
'autoBuyMerchants','autoClaimRewards','autoChristmasGifts','autoDefense',
'rewardSources','autoSummon','summonBanner','summonCount','summonBooster',
'summonDelay','skipAnimation','stopSummonTargets','autoLockHigh','autoDismantle'
,'dismantleRarities','traitUnitUid','traitSlot','targetTraits',
'traitSafetyGuard','traitPool','traitMinTokens','unitSelectedUid',
'unitFeedFruit','unitBulkRarities','unitShinyGuard','statLocks',
'statTargetGrade','autoEquipBestBase','autoRaid','raidBaseId','raidTier',
'raidAutoStart','raidAutoEngage','raidSafeWeepingBud','raidChestSwapTeam',
'raidLootTeamSlot','raidPriority','raidSelectedMaps','raidWaitFallbackFarm',
'raidCooldownUnixEnd','taskPriority','autoVoteBoons','autoReadyNextStage',
'boonPriority','antiAfk','autoTower','towerId','towerAutoStart',
'towerAutoEngage','towerAutoClaim','autoStage','stageMissionId','stageAutoStart'
,'stageAutoEngage','autoSkipCutscenes','afterMatchVote','returnServerMode',
'savedServerPlaceId','savedServerJobId','savedServerIsPrivate','preRunPlaceId',
'preRunJobId','preRunIsPrivate','pendingPostRunReturn','autoReturnPostRun',
'autoExecuteOnTeleport','afkBlackScreen','afkSessionSeconds','afkEarnedGems',
'afkEarnedGold','afkEarnedMedals','afkLastGems','afkLastGold','afkLastMedals',
'webhookEnabled','webhookRaidDrops','webhookUrl','webhookInterval',
'lastWebhookUnix'}local function saveConfig()if not writefile then return false,
'writefile unavailable'end if makefolder then pcall(makefolder,R)end local U={}
if isfile and readfile and isfile(S)then local V,W=pcall(readfile,S)if V and
type(W)=='string'and W~=''then local X,Y=pcall(i.JSONDecode,i,W)if X and type(Y)
=='table'then U=Y end end end for V,W in ipairs(T)do U[W]=Q[W]end local V,W=
pcall(i.JSONEncode,i,U)if not V then return false,tostring(W)end return pcall(
writefile,S,W)end function Q._applyConfigTable(U)if type(U)~='table'then return
false,'invalid table'end local V=0 for W,X in ipairs(T)do if U[X]~=nil then Q[X]
=U[X]V=V+1 end end if V==0 then return false,'no valid config keys'end if Q.
activeTab=='Traits'or Q.activeTab=='Units'then Q.activeTab='Farm'end if
tonumber(Q.raidCooldownUnixEnd)and Q.raidCooldownUnixEnd>os.time()then Q.
raidCooldownEnd=os.clock()+(Q.raidCooldownUnixEnd-os.time())else Q.
raidCooldownUnixEnd=0 Q.raidCooldownEnd=0 end if Q.syncRaidCooldown then Q.
syncRaidCooldown(false)end if type(Q.taskPriority)~='table'or#Q.taskPriority==0
then Q.taskPriority={'autoRaid','autoStage','autoTower','autoBoss',
'fullAutoQuest','autoFarm'}else local W={}for X,Y in ipairs(Q.taskPriority)do W[
Y]=true end for X,Y in ipairs{'autoRaid','autoStage','autoTower','autoBoss',
'fullAutoQuest','autoFarm'}do if not W[Y]then table.insert(Q.taskPriority,Y)end
end end for W,X in ipairs{'abilitySlots','shieldBreakSlots','shieldBrokenSlots'}
do if type(Q[X])=='table'then local Y={}for Z,_ in pairs(Q[X])do local aa=
tonumber(Z)if aa then Y[aa]=(_==true)end end local aa=(X=='shieldBreakSlots')and
1 or 6 for Z=1,10 do if Y[Z]==nil then Y[Z]=(Z<=aa)end end Q[X]=Y end end if
type(Q.boonPriority)~='table'or#Q.boonPriority==0 then Q.boonPriority=
getDefaultBoonPriority()end if Q.syncRaidMapSettings then Q.syncRaidMapSettings(
)end return true end local function loadConfig()if not(isfile and readfile and
isfile(S))then return false end local aa,U=pcall(readfile,S)if not aa or type(U)
~='string'or U==''then return false end local V,W=pcall(i.JSONDecode,i,U)if not
V or type(W)~='table'then return false end return Q._applyConfigTable(W)end
function Q.exportConfigJson()local aa={}for U,V in ipairs(T)do aa[V]=Q[V]end
local U,V=pcall(i.JSONEncode,i,aa)return U and V or nil end function Q.
importConfigJson(aa)if type(aa)~='string'or aa:gsub('%s+','')==''then return
false,'Empty input'end local U,V=pcall(i.JSONDecode,i,aa)if not U or type(V)~=
'table'then return false,'Invalid JSON'end local W,X=Q._applyConfigTable(V)if
not W then return false,X end saveConfig()return true end function Q.
getDefaultRaidPriority()local aa={}if K and K.getBaseIds then local U,V=pcall(K.
getBaseIds)if U and type(V)=='table'then for W,X in ipairs(V)do table.insert(aa,
X)end end end if#aa==0 then aa={'marines','ant_hive','fire_clan','curse_city'}
end return aa end function Q.syncRaidMapSettings()local aa,U=Q.
getDefaultRaidPriority(),{}if type(Q.raidPriority)~='table'then Q.raidPriority={
}end if type(Q.raidSelectedMaps)~='table'then Q.raidSelectedMaps={}end local V={
}local W={}for X,Y in ipairs(aa)do W[Y]=true end for X,Y in ipairs(Q.
raidPriority)do if W[Y]and not U[Y]then U[Y]=true table.insert(V,Y)end end for X
,Y in ipairs(aa)do if not U[Y]then U[Y]=true table.insert(V,Y)end if Q.
raidSelectedMaps[Y]==nil then local Z=K and K.isEventBase and K.isEventBase(Y)Q.
raidSelectedMaps[Y]=not Z end end Q.raidPriority=V end function Q.
getOfferedRaidCandidates()local aa,U={},false if K and K.offeredPairs and I and
I.dailyCurrentDay then local V,W=pcall(function()return K.offeredPairs(I.
dailyCurrentDay())end)if V and type(W)=='table'then for X,Y in ipairs(W)do if Y.
baseId then aa[Y.baseId]=true U=true end end end end Q.syncRaidMapSettings()
local V,W={},{}local function addIfValid(X)local Y=K and K.isEventBase and K.
isEventBase(X)if X and X~=''and X~='offered'and not W[X]and(Y or not U or aa[X])
then W[X]=true table.insert(V,X)end end local X=Q.raidBaseId and Q.raidBaseId~=
''and K and K.isEventBase and K.isEventBase(Q.raidBaseId)if Q.raidBaseId and Q.
raidBaseId~=''and Q.raidBaseId~='offered'then addIfValid(Q.raidBaseId)end if not
X then for Y,Z in ipairs(Q.raidPriority)do if Q.raidSelectedMaps[Z]~=false then
addIfValid(Z)end end end return V,(#V==0)end Q.syncRaidMapSettings()loadConfig()
function Q.restoreIdentity()if not Q.needsElevatedUi then return end local aa=
getthreadidentity or getidentity or(syn and syn.get_thread_identity)local U=
setthreadidentity or setidentity or(syn and syn.set_thread_identity)if type(U)==
'function'then if type(aa)~='function'or(aa()or 0)<8 then pcall(U,8)end end end
do local function pulseAntiAfk()if not Q.antiAfk then return end if e then
pcall(function()e:SendKeyEvent(true,Enum.KeyCode.RightControl,false,game)task.
wait(0.03)e:SendKeyEvent(false,Enum.KeyCode.RightControl,false,game)end)end end
table.insert(Q.connections,j.Idled:Connect(pulseAntiAfk))task.spawn(function()
while Q.running do task.wait(120)if Q.running and Q.antiAfk then pulseAntiAfk()
end end end)end local function queueTeleportReload()local aa=queue_on_teleport
or queueonteleport or(syn and syn.queue_on_teleport)if not aa then return false
end local U=(getgenv and getgenv())or _G local V=tostring(game.PlaceId)..':'..
tostring(game.JobId)if U.__ACX_TP_KEY==V then return true end U.__ACX_TP_KEY=V
return pcall(aa,
'task.spawn(function()\n\t\trepeat task.wait(0.25) until game:IsLoaded()\n\t\tlocal lp = game:GetService("Players").LocalPlayer or game:GetService("Players").PlayerAdded:Wait()\n\t\tif not lp.Character then lp.CharacterAdded:Wait() end\n\t\ttask.wait(1.0)\n\t\tlocal src = nil\n\t\tif isfile and readfile and isfile("ACXStudio/loader.luau") then\n\t\t\tsrc = readfile("ACXStudio/loader.luau")\n\t\telse\n\t\t\tlocal okH, body = pcall(function()\n\t\t\t\treturn game:HttpGet("https://raw.githubusercontent.com/zck1412/Anime-Champ/refs/heads/main/loader.luau")\n\t\t\tend)\n\t\t\tif okH and type(body) == "string" and #body > 100 then src = body end\n\t\tend\n\t\tif src then\n\t\t\tlocal fn = loadstring(src)\n\t\t\tif fn then pcall(fn) end\n\t\tend\n\tend)'
)end local function syncAutoExecuteSetup()saveConfig()if Q.autoExecuteOnTeleport
and not Q.queuedTeleportHook then Q.queuedTeleportHook=true queueTeleportReload(
)end end if not Q.teleportRenderHooked then Q.teleportRenderHooked=true table.
insert(Q.connections,j.OnTeleport:Connect(function()if Q.afkBlackScreen then
pcall(function()game:GetService'RunService':Set3dRenderingEnabled(true)end)end
if Q.autoExecuteOnTeleport then saveConfig()queueTeleportReload()end end))end if
Q.autoExecuteOnTeleport then task.defer(syncAutoExecuteSetup)end local function 
getCharacterParts()local aa=j.Character if not aa then return nil,nil,nil end
local U=aa:FindFirstChildOfClass'Humanoid'local V=aa:FindFirstChild
'HumanoidRootPart'if not U or not V or U.Health<=0 then return nil,nil,nil end
return aa,U,V end local function isEnemyAlive(aa)if not aa or not aa.Parent or a
:GetPlayerFromCharacter(aa)or isChampionModel(aa)or aa:FindFirstAncestor
'Geometry'then return false end local U=aa:FindFirstChildOfClass'Humanoid'local
V=aa:FindFirstChild'HumanoidRootPart'or aa.PrimaryPart return U~=nil and V~=nil
and U.Health>0 end local function resolveWorldName(aa)return(not aa or aa==
'Current')and(j:GetAttribute'OverworldWorldId'or'All')or aa end local function 
isModelInWorld(aa,U)if not U or U=='All'then return true end local V=workspace:
FindFirstChild'Maps'local W=V and V:FindFirstChild(U)if not W then return true
end local X=aa:IsA'BasePart'and aa or(aa:FindFirstChild'HumanoidRootPart'or(aa:
IsA'Model'and aa.PrimaryPart))if not X then return false end local Y,Z,_=pcall(
function()return W:GetBoundingBox()end)if Y and Z and _ then local ab=Z:
PointToObjectSpace(X.Position)return math.abs(ab.X)<=(_.X*0.5+150)and math.abs(
ab.Z)<=(_.Z*0.5+150)end return(X.Position-W:GetPivot().Position).Magnitude<=1200
end local function cancelActiveTween()if Q.activeTween then pcall(function()Q.
activeTween:Cancel()end)Q.activeTween=nil end end local function moveToCFrame(aa
,ab,U)if Q.moveMode=='Instant'then cancelActiveTween()aa.CFrame=ab return end
local V=(aa.Position-ab.Position).Magnitude if V<2 then cancelActiveTween()aa.
CFrame=ab return end local W=math.clamp(V/math.max(Q.tweenSpeed,10),0.05,8)
cancelActiveTween()local X=b:Create(aa,TweenInfo.new(W,Enum.EasingStyle.Linear,
Enum.EasingDirection.Out),{CFrame=ab})Q.activeTween=X X:Play()if U then X.
Completed:Wait()end end local function retreatUnits()if not Q.autoRetreatOnStop
then return end local aa=c:FindFirstChild'Network'local ab=aa and aa:
FindFirstChild'RetreatUnits'if ab and ab:IsA'RemoteEvent'then pcall(function()ab
:FireServer()end)end end local function ensureWorldTravel(aa,ab)if not Q.
autoWorldTravel or not aa or aa=='All'then return end if j:GetAttribute
'OverworldWorldId'==aa or(os.clock()-Q.lastTravelAttempt)<3 then return end Q.
lastTravelAttempt=os.clock()local U=c:FindFirstChild'Network'local V=U and U:
FindFirstChild'Overworld_Travel'if V and V:IsA'RemoteFunction'then if ab then ab
.Text='  Traveling to '..aa..'...'end pcall(function()V:InvokeServer(aa)end)task
.wait(1.2)end end local function triggerPrompt(aa)if not aa or typeof(aa)~=
'Instance'or not aa:IsA'ProximityPrompt'or not aa:IsDescendantOf(workspace)then
return end if fireproximityprompt then pcall(fireproximityprompt,aa)else pcall(
function()aa:InputHoldBegin()task.wait(math.max(aa.HoldDuration,0.05))aa:
InputHoldEnd()end)end end local function clickGuiButton(aa)if not aa or not aa:
IsA'GuiButton'then return false end if firesignal then pcall(firesignal,aa.
Activated)pcall(firesignal,aa.MouseButton1Click)return true end return false end
local function getPromptPosition(aa)local ab=aa.Parent if ab:IsA'BasePart'then
return ab.Position end if ab:IsA'Attachment'and ab.Parent:IsA'BasePart'then
return ab.Parent.Position end if ab:IsA'Model'then return ab:GetPivot().Position
end return nil end local function findInstancePosition(aa)if not aa then return
nil end if aa:IsA'BasePart'then return aa.Position end if aa:IsA'Model'then
return aa:GetPivot().Position end local ab=aa:FindFirstChildWhichIsA('BasePart',
true)return ab and ab.Position or nil end local function worldOfInstance(aa)
local ab=workspace:FindFirstChild'Maps'if not ab or not aa then return nil end
local U=aa while U and U.Parent do if U.Parent==ab then return U.Name end U=U.
Parent end return nil end local function formatSeconds(aa)aa=math.max(0,math.
floor(aa))local ab,U=math.floor(aa/60),aa%60 return ab>0 and string.format(
'%dm %02ds',ab,U)or string.format('%ds',U)end local function getWorldChoices()
local aa={{label='Current World',value='Current'},{label='All Worlds',value=
'All'}}local ab=workspace:FindFirstChild'Maps'if ab then for U,V in ipairs(ab:
GetChildren())do table.insert(aa,{label=V.Name,value=V.Name})end end return aa
end local function getRarityChoices()local aa=(F and F.ORDER)or{'Common','Rare',
'Epic','Legendary','Mythic','Secret'}local ab={}for U,V in ipairs(aa)do local W=
(F and F.getDisplayName and F.getDisplayName(V))or V table.insert(ab,{label=W,
value=V})end return ab end local function getBannerChoices()local aa=(z and z.
orderedIds and z.orderedIds())local ab={}if type(aa)=='table'and#aa>0 then for U
,V in ipairs(aa)do local W=E and E[V]table.insert(ab,{label=((W and W.
displayName)or V)..' ('..V..')',value=V})end else for U,V in ipairs(P.
FALLBACK_BANNERS)do local W=E and E[V.id]table.insert(ab,{label=((W and W.
displayName)or V.name)..' ('..V.id..')',value=V.id})end end return ab end local 
function getTraitChoices()local aa={}for ab,U in ipairs((w and w.ids and w.ids()
)or{})do local V=w.get and w.get(U)table.insert(aa,{label=string.format(
'%s [%s]',(V and V.displayName)or U,(V and V.rarity)or''),value=U})end if#aa==0
then for ab,U in ipairs(P.FALLBACK_TRAITS)do table.insert(aa,U)end end table.
sort(aa,function(ab,U)return ab.label<U.label end)return aa end local function 
getAbilitySlotChoices()local aa,ab={},getDataSnapshot()local U=ab and ab.
EquippedChampions or{}local V=ab and ab.Champions or{}for W=1,10 do local X=U[W]
local Y=X and V[X]local Z='Slot '..W if Y and Y.id then local _,ac=pcall(x and x
.get or function()return nil end,Y.id)local ad=(_ and type(ac)=='table'and ac.
displayName)or tostring(Y.id)Z=string.format('Slot %d: %s',W,ad)end table.
insert(aa,{label=Z,value=W})end return aa end local function isChestEligible(aa,
ab)if not aa or not aa.Parent then return false,nil,false end local ac=aa:
GetAttribute'ChestId'if not ac then return false,nil,false end if C and C.
mayClaim then if not C.mayClaim(aa:GetAttribute(C.ATTRIBUTE),j.UserId)then
return false,ac,false end end local ad=aa:GetAttribute((C and C.KEY_ATTRIBUTE)or
'LockKeyItemId')if ad~=nil and tostring(ad)~=''then local U=aa:GetAttribute((C
and C.FREE_ATTRIBUTE)or'LockFreeUserIds')local V=U~=nil and C and C.mayClaim and
C.mayClaim(U,j.UserId)if not V then if not ab then return false,ac,true end
local W=getDataSnapshot()local X=(W and W.Items and W.Items[ad])or 0 if not(C
and C.opensFor and C.opensFor(U,j.UserId,X))then return false,ac,true end end
end return true,ac,(ad~=nil)end local function openEligibleChests(aa,ab,ac)local
ad=c:FindFirstChild'Network'local U=ad and ad:FindFirstChild'OpenChest'if not U
then return 0 end local V=0 for W,X in ipairs(f:GetTagged'Chest')do if(not aa or
aa=='All'or isModelInWorld(X,aa))then local Y,Z,_=isChestEligible(X,ab)if Y then
local ae,af,ag=getCharacterParts()local ah=findInstancePosition(X)if ag and ah
then if ac then pcall(function()ac.Text=string.format('  Opening %sChest: %s',_
and'Key 'or'',tostring(Z))end)end if(ag.Position-ah).Magnitude>14 then
moveToCFrame(ag,CFrame.lookAt(ah+Vector3.new(0,0,4),ah),true)task.wait(0.1)end
for ai,aj in ipairs(X:GetDescendants())do if aj:IsA'ProximityPrompt'and aj.
Enabled then triggerPrompt(aj)end end pcall(function()U:FireServer(Z)end)V=V+1
task.wait(0.25)if Q.restoreIdentity then Q.restoreIdentity()end end end end end
return V end function Q.hasEligibleChest(aa,ab)for ac,ad in ipairs(f:GetTagged
'Chest')do if(not aa or aa=='All'or isModelInWorld(ad,aa))then if
isChestEligible(ad,ab)then return true end end end return false end function Q.
getActiveTeamSlot()local aa=getDataSnapshot()if not aa then return 1 end local
ab=m(c:FindFirstChild'Shared'and c.Shared:FindFirstChild'SavedTeams')if ab and
ab.active then local ac,ad=pcall(ab.active,aa.SavedTeams,aa.ActiveTeam,aa.
Champions or{},aa.EquipSlots or 5,aa.EquippedChampions or{})if ac and type(ad)==
'number'and ad>=1 and ad<=5 then return ad end end local ac=tonumber(aa.
ActiveTeam)if ac and ac>=1 and ac<=5 then return ac end return 1 end function Q.
switchToTeamSlot(aa)local ab=tonumber(aa)if not ab or ab<1 or ab>5 then return
false end local ac=c:FindFirstChild'Network'local ad=ac and ac:FindFirstChild
'SwitchTeam'if not ad then return false end pcall(function()ad:FireServer(ab)end
)return true end function Q.getTeamSlotChoices()local aa=getDataSnapshot()local
ab=(aa and type(aa.SavedTeams)=='table')and aa.SavedTeams or{}local ac=Q.
getActiveTeamSlot()local ad={}for af=1,5 do local ag='Team '..tostring(af)if af
==ac then ag=ag..' (Active)'else local ah=ab[tostring(af)]or ab[af]local ai=
type(ah)=='table'and#ah or 0 ag=ag..(ai>0 and(' ('..ai..' units)')or' (Empty)')
end table.insert(ad,{label=ag,value=af})end return ad end local function 
getChampionInfo(aa)if x and x.get then local ab,ac=pcall(x.get,aa)if ab and ac
then return ac.displayName or aa,ac.rarity or'Common'end end return tostring(aa)
,'Common'end local function getEquippedSet(aa)local ab={}for ac,ad in pairs((aa
and aa.EquippedChampions)or{})do ab[ad]=true end return ab end local function 
getChampTrait(aa,ab)local ac=aa and aa.traits if type(ac)~='table'then return
nil end return ac[tostring(ab)]or ac[ab]end local function getChampionChoices()
local aa=getDataSnapshot()if not aa or not aa.Champions then return{}end local
ab,ac=getEquippedSet(aa),{}for ad,af in pairs(aa.Champions)do local ag,ah=
getChampionInfo(af.id)local ai=(G and G.resolve)and G.resolve(af).level or 1
local aj={}if ab[ad]then table.insert(aj,'EQ')end if af.locked then table.
insert(aj,'LOCK')end if af.shiny then table.insert(aj,'SHINY')end local U=#aj>0
and(' ['..table.concat(aj,',')..']')or''table.insert(ac,{label=string.format(
'%s Lv.%d %d* (%s)%s [%s/%s]',ag,ai,af.stars or 0,ah,U,tostring(getChampTrait(af
,1)or'-'),tostring(getChampTrait(af,2)or'-')),value=ad,level=ai})end table.sort(
ac,function(ad,af)if ad.level~=af.level then return ad.level>af.level end return
ad.label<af.label end)return ac end local function getBannerPoolChoices()local
aa={}if z and z.poolIds then local ab,ac=pcall(z.poolIds,Q.summonBanner)if ab
and type(ac)=='table'then for ad,af in ipairs(ac)do local ag,ah=getChampionInfo(
af)table.insert(aa,{label=string.format('%s [%s]',ag,ah),value=af})end end end
return aa end local function getFruitChoices()local aa={{label=
'Auto (Best Available)',value='auto'}}if y and y.ids then for ab,ac in ipairs(y.
ids())do if y.isFeedable and y.isFeedable(ac)then local ad=y.get(ac)table.
insert(aa,{label=(ad and ad.displayName)or ac,value=ac})end end end return aa
end local function lockHighRarityAndShiny()local aa=getDataSnapshot()if not aa
or not aa.Champions then return 0 end local ab,ac={},0 for ad,af in pairs(aa.
Champions)do if not af.locked then local ag,ah=getChampionInfo(af.id)if af.shiny
==true or ah=='Mythic'or ah=='Secret'then ab[ad]=true ac=ac+1 end end end if ac>
0 then local ad=c:FindFirstChild'Network'and c.Network:FindFirstChild
'SetChampionLocks'if ad then pcall(function()ad:InvokeServer(ab)end)end end
return ac end local function dismantleByRarity(aa,ab,ac)local ad=
getDataSnapshot()if not ad or not ad.Champions then return 0 end local af,ag=
getEquippedSet(ad),{}for ah,ai in pairs(ad.Champions)do if not ai.locked and not
af[ah]and not(ab and ai.shiny==true)then local aj,U=getChampionInfo(ai.id)if aa[
U]then table.insert(ag,ah)end end end if#ag>0 then local ah=c:FindFirstChild
'Network'and c.Network:FindFirstChild'DismantleChampions'if ah then local ai,aj=
pcall(function()return ah:InvokeServer(ag)end)if ai and aj and aj.success then
if ac then ac.Text=string.format('  Dismantled %d champion(s)',#ag)end return#ag
end end end return 0 end local function equipBestBaseStatsAction(aa,ab)local ac=
getDataSnapshot()if not ac or not ac.Champions or not A or not H then return end
local ad={}for af,ag in pairs(ac.Champions)do local ah=table.clone(ag)ah.
total_xp=0 ad[af]=ah end local af=H.resolve(ac)local ag=ac.EquippedChampions or{
}local ah=A.pickBest(ad,af,ag)if not ah then return end local ai=(#ah==#ag)if ai
then local aj={}for U,V in ipairs(ag)do aj[V]=true end for U,V in ipairs(ah)do
if not aj[V]then ai=false break end end end if ai then if not ab and aa then aa.
Text='  Units: Already wearing best base team!'end return end local aj=c:
FindFirstChild'Network'and c.Network:FindFirstChild'SetEquippedChampions'if aj
then aj:FireServer(ah)if aa then local U={}for V,W in ipairs(ah)do local X=ac.
Champions[W]if X then table.insert(U,(getChampionInfo(X.id)))end end aa.Text=
'  Base Best ('..#ah..'): '..table.concat(U,', ')end end end local function 
dismissBannerCutsceneOverlay()for aa,ab in ipairs(k:GetChildren())do if ab:IsA
'ScreenGui'and ab.Enabled and ab.Name~=l then local ac=ab.Name:lower()if ac:find
'summon'or ac:find'unlock'or ac:find'reveal'then local ad=false for af,ag in
ipairs(ab:GetDescendants())do if ag:IsA'GuiButton'and ag.Visible then local ah=
ag:IsA'TextButton'and ag.Text:lower()or''if ah==''or ah:find'skip'or ah:find
'continue'or ah:find'tap'or ah:find'close'then if clickGuiButton(ag)then ad=true
end end end end if not ad and getconnections then for af,ag in ipairs(ab:
GetDescendants())do if ag:IsA'GuiButton'and ag.Visible then pcall(function()for
ah,ai in ipairs(getconnections(ag.Activated))do ai:Fire()ad=true end end)if ad
then break end end end end end end end end local function runOneSummon(aa)local
ab=c:FindFirstChild'Network'and c.Network:FindFirstChild'PullFromBanner'if not
ab then return end if Q.autoDismantle and next(Q.dismantleRarities)~=nil then
dismantleByRarity(Q.dismantleRarities,true,nil)end local ac=tonumber(Q.
summonCount)or 10 local ad=getDataSnapshot()if ad and type(ad.Champions)==
'table'then local af=0 for ag in pairs(ad.Champions)do af=af+1 end local ag=
tonumber(ad.ChampionStorageCapacity)or tonumber(j:GetAttribute
'ChampionStorageCapacity')or 50 local ah=math.max(0,ag-af)if ah<=0 then if aa
then aa.Text='  Summon: Storage full'end Q.autoSummon=false return end if ac>ah
then ac=ah end end local af,ag if E and z and z.maxPulls and E[Q.summonBanner]
then local ah,ai=pcall(function()return require(c.Shared.RepairRules)end)local
aj=0 if ah and ai and ai.extraPulls and ad then aj=tonumber(ai.extraPulls(ad.
Repaired,ad.ExtraPulls))or 0 else local U,V=pcall(function()return require(c.
Config.Repairs)end)if U and ah and V and V.summonSizes and ai and ai.isRepaired
and ad then for W,X in ipairs(V.summonSizes())do if ai.isRepaired(ad.Repaired,X.
id)and X.opens and X.opens.kind=='summon_pulls'then aj=aj+(X.opens.amount or X.
opens.pulls or 0)end end end end af=z.maxPulls(E[Q.summonBanner],aj)if type(af)
=='number'and af>0 then if ac>af then ac=af end if z.boostedPulls then ag=z.
boostedPulls(af)end end end local ah={}if ad and type(ad.Champions)=='table'then
for ai in pairs(ad.Champions)do ah[ai]=true end end local ai=(Q.summonBooster~=
'none')and Q.summonBooster or nil if ai and((ad and ad.Items and ad.Items[ai])or
0)<=0 then ai=nil end if ai and type(ag)=='number'and ac<ag then ai=nil end
local aj,U=pcall(function()if ai then return ab:InvokeServer(Q.summonBanner,ac,
ai)end return ab:InvokeServer(Q.summonBanner,ac)end)if not aj or type(U)~=
'table'then if aa then aa.Text='  Summon failed'end return end local V=(#U>0 and
U)or U.champions or U.pulls or U.results or U.pulled or{}local W=U.success or(
type(V)=='table'and#V>0)if not W then if aa then aa.Text='  Summon: '..tostring(
U.reason or U.error or'stopped')end Q.autoSummon=false return end if Q.
skipAnimation then dismissBannerCutsceneOverlay()end local X,Y=0 for Z,_ in
ipairs(V)do X=X+1 local ak=type(_)=='table'and(_.id or(type(_.championData)==
'table'and _.championData.id)or _.championId or _.characterId)or _ if type(ak)==
'string'and Q.stopSummonTargets[ak]then Y=getChampionInfo(ak)end end if not Y
and next(Q.stopSummonTargets)~=nil then local ak=getDataSnapshot()if ak and
type(ak.Champions)=='table'then for Z,_ in pairs(ak.Champions)do if not ah[Z]and
type(_)=='table'and type(_.id)=='string'and Q.stopSummonTargets[_.id]then Y=
getChampionInfo(_.id)break end end end end if Y then Q.autoSummon=false
saveConfig()end if Q.autoLockHigh then lockHighRarityAndShiny()end if Q.
autoEquipBestBase then equipBestBaseStatsAction(aa,true)end if Q.autoDismantle
and next(Q.dismantleRarities)~=nil then dismantleByRarity(Q.dismantleRarities,
true,nil)end if Y then Q.autoSummon=false if aa then aa.Text=
'  Summon: Got target '..Y..'!'end elseif aa then aa.Text=string.format(
'  Summoned %dx (%d new)',ac,X)end end local function runTraitRerollStep(aa)
local ab=Q.traitUnitUid if not ab then if aa then aa.Text=
'  Traits: Select a champion first'end Q.autoTraitReroll=false return end if
next(Q.targetTraits)==nil then if aa then aa.Text=
'  Traits: Select target traits'end Q.autoTraitReroll=false return end local ac=
getDataSnapshot()local ad=ac and ac.Champions and ac.Champions[ab]if not ad then
if aa then aa.Text='  Traits: Champion not found'end Q.autoTraitReroll=false
return end local af=(Q.traitPool=='holiday')and'holiday'or'normal'local ag=(af==
'holiday')and'holiday_trait_tokens'or'trait_tokens'local ah=(ac.Items and ac.
Items[ag])or 0 if ah<1 then if aa then aa.Text=(af=='holiday')and
'  Traits: Out of Holiday Tokens'or'  Traits: Out of Trait Tokens'end Q.
autoTraitReroll=false return end local ai=ad.traits or{}local function kept(aj)
local ak=getChampTrait(ad,aj)if ak and Q.targetTraits[ak]then return true end if
ak and Q.traitSafetyGuard and w and w.get then local U=w.get(ak)if U and(U.
rarity=='Mythic'or U.rarity=='Secret')then return true end end return false end
local aj if Q.traitSlot==1 or Q.traitSlot==2 then if kept(Q.traitSlot)then if aa
then aa.Text=string.format('  Traits: Slot %d kept (%s)',Q.traitSlot,tostring(
getChampTrait(ad,Q.traitSlot)))end Q.autoTraitReroll=false return end aj=Q.
traitSlot else if not kept(1)then aj=1 elseif not kept(2)then aj=2 else if aa
then aa.Text='  Traits: Both slots kept!'end Q.autoTraitReroll=false return end
end local ak=c:FindFirstChild'Network'and c.Network:FindFirstChild
'RerollChampionTrait'if not ak then return end local U,V=pcall(function()return
ak:InvokeServer(ab,tostring(aj),af)end)if U and type(V)=='table'and V.success
then local W=V.trait or V.traitId or'?'if aa then aa.Text=string.format(
'  Trait Slot %d -> %s (%d left)',aj,tostring(W),ah-1)end if Q.targetTraits[W]
and Q.traitSlot~=0 then Q.autoTraitReroll=false if aa then aa.Text=
'  Traits: HIT '..tostring(W)..'!'end end else Q.autoTraitReroll=false if aa
then aa.Text='  Traits stopped: '..tostring(U and(V and V.reason)or V)end end
end local aa={F=1,D=2,C=3,B=4,A=5,S=6,SS=7,SSS=8}local function 
getChampStatGrades(ab)local ac=ab and ab.stat_rolls if type(ac)~='table'then
return'-','-','-'end local function g(ad)return(type(ac[ad])=='table'and ac[ad].
grade)or'-'end return tostring(g'strength'),tostring(g'spirit'),tostring(g
'vitality')end local function runStatRerollStep(ab)local ac=Q.unitSelectedUid if
not ac then if ab then ab.Text='  Stats: Select a champion in Units'end Q.
autoStatReroll=false return end local ad=getDataSnapshot()local af=ad and ad.
Champions and ad.Champions[ac]if not af then if ab then ab.Text=
'  Stats: Champion not found'end Q.autoStatReroll=false return end local ag=(ad.
Items and ad.Items.stat_reroll)or 0 if ag<1 then if ab then ab.Text=
'  Stats: Out of Stat Rerolls'end Q.autoStatReroll=false return end local ah={}
for ai,aj in ipairs{'strength','spirit','vitality'}do if Q.statLocks[aj]then
table.insert(ah,aj)end end if#ah>=3 then if ab then ab.Text=
'  Stats: All 3 stats locked!'end Q.autoStatReroll=false return end local ai=(ad
.Items and ad.Items.stat_lock)or 0 if#ah>0 and ai<#ah then if ab then ab.Text=
string.format('  Stats: Need %d Stat Lock(s)',#ah)end Q.autoStatReroll=false
return end local aj=aa[Q.statTargetGrade]or 6 if(Q.statTargetGrade=='SS'or Q.
statTargetGrade=='SSS')and(af.stars or 0)<3 then Q.autoStatReroll=false if ab
then ab.Text='  Stats: Need 3*+ for SS/SSS!'end return end local ak,U=true,af.
stat_rolls or{}for V,W in ipairs{'strength','spirit','vitality'}do if not Q.
statLocks[W]then local X=type(U[W])=='table'and U[W].grade or'F'if(aa[X]or 1)<aj
then ak=false break end end end if ak then Q.autoStatReroll=false if ab then ab.
Text='  Stats: Target '..tostring(Q.statTargetGrade)..'+ reached!'end return end
local V=c:FindFirstChild'Network'and c.Network:FindFirstChild
'RerollChampionStats'if not V then return end local W,X=pcall(function()return V
:InvokeServer(ac,ah)end)if W and type(X)=='table'and X.success~=false then local
Y,Z,_=getChampStatGrades(getDataSnapshot()and getDataSnapshot().Champions[ac]or
af)if ab then ab.Text=string.format('  Stats -> STR:%s SPI:%s VIT:%s (%d left)',
Y,Z,_,ag-1)end else Q.autoStatReroll=false if ab then ab.Text=
'  Stats stopped: '..tostring(W and(X and X.reason)or X)end end end do local ab=
c:FindFirstChild'Network'local ac=m(n and n:FindFirstChild'ItemDefs')local 
function resolveItemName(ad)local af=tostring(ad or'Item')if ac then local ag,ah
=pcall(function()if ac.get then return ac.get(af)end return ac[af]end)if ag and
type(ah)=='table'and(ah.displayName or ah.name)then return tostring(ah.
displayName or ah.name)end end return af end local function recordRaidItem(ad,af
)local ag=tonumber(af)or 1 if ag<=0 then return end local ah=resolveItemName(ad)
Q.raidRunDrops[ah]=(Q.raidRunDrops[ah]or 0)+ag Q.raidSessionDrops[ah]=(Q.
raidSessionDrops[ah]or 0)+ag end local function collectDropsFromTable(ad)if
type(ad)~='table'then return end for af,ag in pairs(ad)do if type(ag)=='number'
then recordRaidItem(af,ag)elseif type(ag)=='table'then recordRaidItem(ag.itemId
or ag.id or ag.name or ag.resourceId or af,ag.amount or ag.count or ag.qty or ag
.quantity or 1)end end end if ab then local ad=ab:FindFirstChild
'OverworldBoss_ChestCooldown'if ad and ad:IsA'RemoteEvent'then table.insert(Q.
connections,ad.OnClientEvent:Connect(function(af,ag)local ah=type(af)=='number'
and af or(type(ag)=='number'and ag)or(type(af)=='table'and(af.remaining or af.
cooldown or af.seconds or af.duration))if ah and ah>0 then Q.bossCooldownEnd=(ah
>1000000000)and(os.clock()+math.max(0,ah-os.time()))or(os.clock()+ah)end end))
end local af=ab:FindFirstChild'AwardDrops'if af and af:IsA'RemoteEvent'then
table.insert(Q.connections,af.OnClientEvent:Connect(function(ag)if(workspace:
GetAttribute'GamemodeId'or'')~='raid'then return end if type(ag)=='table'then
collectDropsFromTable(ag)elseif ag~=nil then recordRaidItem(ag,1)end end))end
local ag=ab:FindFirstChild'ResourcesGet_Show'if ag and ag:IsA'RemoteEvent'then
table.insert(Q.connections,ag.OnClientEvent:Connect(function(ah,ai)if(workspace:
GetAttribute'GamemodeId'or'')~='raid'then return end if type(ah)=='table'then
collectDropsFromTable(ah)elseif type(ah)=='string'then recordRaidItem(ah,
tonumber(ai)or 1)end end))end local ah=ab:FindFirstChild'MatchResults_Snapshot'
if ah and ah:IsA'RemoteEvent'then table.insert(Q.connections,ah.OnClientEvent:
Connect(function(ai)if type(ai)~='table'then return end local aj=workspace:
GetAttribute'GamemodeId'or''if aj~='raid'and ai.mode~='raid'then return end if
type(ai.rewards)=='table'then collectDropsFromTable(ai.rewards)end local ak=
next(Q.raidRunDrops)~=nil if ak and Q.webhookRaidDrops and Q.
sendRaidDropsWebhook then local U={}for V,W in pairs(Q.raidRunDrops)do U[V]=W
end Q.raidRunDrops={}task.spawn(function()Q.sendRaidDropsWebhook(U,ai.outcome)
end)else Q.raidRunDrops={}end end))end local ai=ab:FindFirstChild'Tower_Result'
if ai and ai:IsA'RemoteEvent'then table.insert(Q.connections,ai.OnClientEvent:
Connect(function(aj)Q.pendingTowerResult=aj end))end local aj=ab:FindFirstChild
'Gamemode_RunReset'if aj and aj:IsA'RemoteEvent'then table.insert(Q.connections,
aj.OnClientEvent:Connect(function()Q.pendingTowerResult=nil Q.raidRunDrops={}end
))end local ak=ab:FindFirstChild'Departure_Refused'if ak and ak:IsA'RemoteEvent'
then table.insert(Q.connections,ak.OnClientEvent:Connect(function(U,V)if Q.
checkRaidWaitFromReasons then Q.checkRaidWaitFromReasons(U)Q.
checkRaidWaitFromReasons(V)end end))end end end local function 
getTeleportDestinations(ab)local ac={}if ab=='Worlds'then local ad=(M and M.
getReleasedWorlds and M.getReleasedWorlds())or{}if#ad>0 then for af,ag in
ipairs(ad)do table.insert(ac,{label=(ag.displayName or ag.id)..' ('..ag.id..')',
value=ag.id,kind='world',worldId=ag.id})end elseif workspace:FindFirstChild
'Maps'then for af,ag in ipairs(workspace.Maps:GetChildren())do table.insert(ac,{
label=ag.Name,value=ag.Name,kind='world',worldId=ag.Name})end end elseif ab==
'Hub'and B then if B.cityDestinations then local ad,af=pcall(B.cityDestinations)
if ad and type(af)=='table'then for ag,ah in ipairs(af)do local ai=type(ah)==
'table'and ah.id or tostring(ah)table.insert(ac,{label=type(ah)=='table'and(ah.
label or ai)or ai,value=ai,kind='hub',warpId=ai})end end end if B.
worldDestinations then local ad,af=pcall(B.worldDestinations)if ad and type(af)
=='table'then for ag,ah in ipairs(af)do local ai=type(ah)=='table'and ah.id or
tostring(ah)table.insert(ac,{label='World: '..ai,value='world:'..ai,kind='hub',
warpId=ai})end end end elseif ab=='NPCs'then for ad,af in ipairs(f:GetTagged
'Npc')do table.insert(ac,{label=string.format('%s [%s]',af:GetAttribute'NpcId'or
af.Name,worldOfInstance(af)or'?'),value=af:GetFullName(),kind='inst',instance=af
,worldId=worldOfInstance(af)or'?'})end elseif ab=='BossGates'then for ad,af in
ipairs(f:GetTagged'BossGate')do local ag=af:GetAttribute'WorldId'or
worldOfInstance(af)or'?'table.insert(ac,{label='Boss Gate ['..tostring(ag)..']',
value=af:GetFullName(),kind='inst',instance=af,worldId=ag})end elseif ab==
'Banners'then for ad,af in ipairs(f:GetTagged'Banner')do local ag=
worldOfInstance(af)or'?'table.insert(ac,{label=string.format('%s [%s]',af.Name,
ag),value=af:GetFullName(),kind='inst',instance=af,worldId=ag})end elseif ab==
'Merchants'then local ad={}for af,ag in ipairs(f:GetTagged'Npc')do local ah=
tostring(ag:GetAttribute'NpcId'or ag.Name)if ah:lower():find'merchant'then local
ai=worldOfInstance(ag)or'?'if not ad[ah..'@'..ai]then ad[ah..'@'..ai]=true table
.insert(ac,{label=string.format('%s [%s]',ah,ai),value=ag:GetFullName(),kind=
'inst',instance=ag,worldId=ai})end end end elseif ab=='Machines'then for ad,af
in ipairs(f:GetTagged'LobbyMachine')do local ag=worldOfInstance(af)or
'champion_city'table.insert(ac,{label=string.format('%s [%s]',af.Name,ag),value=
af:GetFullName(),kind='inst',instance=af,worldId=ag})end end table.sort(ac,
function(ad,af)return ad.label<af.label end)return ac end local function 
executeTeleport(ab,ac)if not ab then if ac then ac.Text=
'  Teleport: Select a destination'end return end local ad=c:FindFirstChild
'Network'if ab.kind=='world'then local af=ad and ad:FindFirstChild
'Overworld_Travel'if af and af:IsA'RemoteFunction'then if ac then ac.Text=
'  Warping -> '..ab.worldId end pcall(function()af:InvokeServer(ab.worldId)end)
end elseif ab.kind=='hub'then local af=t and t.Warp and pcall(t.Warp,ab.warpId)
if not af then local ag=ad and ad:FindFirstChild'HubWarp_Request'if ag and ag:
IsA'RemoteFunction'then pcall(function()ag:InvokeServer(ab.warpId)end)end end if
ac then ac.Text='  Hub Warp -> '..tostring(ab.warpId)end elseif ab.kind=='inst'
and ab.instance and ab.instance.Parent then if ab.worldId and ab.worldId~='?'and
j:GetAttribute'OverworldWorldId'~=ab.worldId then local af=ad and ad:
FindFirstChild'Overworld_Travel'if af and af:IsA'RemoteFunction'then pcall(
function()af:InvokeServer(ab.worldId)end)task.wait(1)end end local af=
findInstancePosition(ab.instance)local ag,ah,ai=getCharacterParts()if af and ai
then cancelActiveTween()ai.CFrame=CFrame.new(af+Vector3.new(0,3,4))if ac then ac
.Text='  Teleported -> '..ab.label end end end end local function 
getActiveMerchantSet()return{GoldMerchant=true,RaidMerchant=true,TowerMerchant=
true,CandyCaneMerchant=true,DefenseMerchant=true,ShardMerchant=true}end local 
function getOfferPurchaseCap(ab,ac,ad,af)local ah=(J and J.getPackSize and J.
getPackSize(ac))or(ac.packSize or 1)local ai=(J and J.maxQuantity)or 99 if J and
J.getMaxPurchaseQuantity then local aj,ak=pcall(J.getMaxPurchaseQuantity,ac)if
aj and type(ak)=='number'and ak>0 then ai=math.min(ai,ak)end end if ad and J and
J.weeklyLeft and J.weeklyKey then local aj=ad.MerchantWeeklyBuys and ad.
MerchantWeeklyBuys[J.weeklyKey(ab,ac.itemId)]local ak,U=pcall(J.weeklyLeft,ac,aj
,af or 0)if ak and type(U)=='number'and U>=0 then ai=math.min(ai,U)end elseif ac
.weeklyLimit then ai=math.min(ai,ac.weeklyLimit)end return math.max(0,ai),ah end
local function getMerchantItemChoices()local ab,ac={},{}if not J or not J.getAll
then return ac end local ad=getActiveMerchantSet()local af=false for ah,ai in
pairs(Q.selectedMerchants)do if ai and ad[ah]then af=true break end end if not
af then return ac end local ah=getDataSnapshot()local ai=workspace:
GetServerTimeNow()local aj=(I and I.dailyWeekOf)and I.dailyWeekOf(ai)or 0 local
ak={gold='Gold',raid_medal='Medals',tower_coin='Tower Coins',candy_cane=
'Candy Canes',defense_crystals='Defense Crystals',comet_shard='Comet Shards'}for
U,V in pairs(J.getAll())do if ad[U]and Q.selectedMerchants[U]then local W=ak[V.
currencyId]or tostring(V.currencyId or'')for X,Y in ipairs(V.offers or{})do if Y
.itemId and not ab[Y.itemId]then ab[Y.itemId]=true local Z=y and y.get and y.
get(Y.itemId)local _,al=getOfferPurchaseCap(U,Y,ah,aj)local am=(J.getTotalPrice
and J.getTotalPrice(Y,al))or(Y.price or 0)local an=(_>0)and _ or((J.maxQuantity)
or 99)table.insert(ac,{label=string.format('%s (%s %s, Max %d)',(Z and Z.
displayName)or Y.itemId,tostring(am),W,an),value=Y.itemId,maxQty=an})end end end
end table.sort(ac,function(al,am)return al.label<am.label end)return ac end
function Q.pruneMerchantItemsForSelected()local ab={}for ac,ad in ipairs(
getMerchantItemChoices())do ab[ad.value]=true end for ac in pairs(Q.
selectedMerchantItems)do if not ab[ac]then Q.selectedMerchantItems[ac]=nil end
end end function Q.getMerchantCostSummary()local ab=getDataSnapshot()local ac=(
ab and ab.Items)or{}local ad=getActiveMerchantSet()local af={gold='Gold',
raid_medal='Raid Medals',tower_coin='Tower Coins',candy_cane='Candy Canes',
defense_crystals='Defense Crystals',comet_shard='Comet Shards'}local ah=string.
format('Gold: %d | Medals: %d | Tower: %d | Candy: %d',ac.gold or 0,ac.
raid_medal or 0,ac.tower_coin or 0,ac.candy_cane or 0)local ai=false for aj,ak
in pairs(Q.selectedMerchants)do if ak and ad[aj]then ai=true break end end if
not ai or not J or not J.getAll then return ah..
'\nSelect a Merchant to view costs.'end local aj=next(Q.selectedMerchantItems)~=
nil local ak=workspace:GetServerTimeNow()local al=(I and I.dailyWeekOf)and I.
dailyWeekOf(ak)or 0 local am,an={},{}for U,V in pairs(J.getAll())do if ad[U]and
Q.selectedMerchants[U]then local W=ac[V.currencyId]or 0 local X=af[V.currencyId]
or tostring(V.currencyId or'')for Y,Z in ipairs(V.offers or{})do if not aj or Q.
selectedMerchantItems[Z.itemId]then local _,ao=getOfferPurchaseCap(U,Z,ab,al)
local ap=math.clamp(math.floor(tonumber(Q.merchantItemQtys and Q.
merchantItemQtys[Z.itemId])or 0),0,math.max(_,1))local aq=(J.getTotalPrice and J
.getTotalPrice(Z,ao))or(Z.price or 0)if aq>0 and _>=ao then local ar=math.floor(
W/aq)local as=math.floor(_/ao)local at=(ap>0)and math.min(math.floor(ap/ao),as)
or math.min(ar,as)if ap>0 and at==0 and ap<ao then at=1 end local au=at*aq an[X]
=(an[X]or 0)+au local av=y and y.get and y.get(Z.itemId)local aw=(av and av.
displayName)or Z.itemId table.insert(am,string.format(
'\u{2022} %s x%d = %d %s%s',aw,at*ao,au,X,W<au and' (Short!)'or''))end end end
end end if#am==0 then return ah..'\nNo matching offers.'end local ao={}for ap,aq
in pairs(an)do table.insert(ao,string.format('%d %s',aq,ap))end table.sort(ao)
return ah..'\nTotal Cost: '..table.concat(ao,' + ')..'\n'..table.concat(am,'\n')
end local function runAutoBuyMerchants(ab,ac)if not J or not J.getAll then
return 0 end local ad=c:FindFirstChild'Network'and c.Network:FindFirstChild
'PurchaseMerchantOffer'local af=getDataSnapshot()if not ad or not af then return
0 end local ah=getActiveMerchantSet()local ai,aj=false,next(Q.
selectedMerchantItems)~=nil for ak,al in pairs(Q.selectedMerchants)do if al and
ah[ak]then ai=true break end end if not ai then if ac and ab then ab.Text=
'  Merchants: Select a merchant first'end return 0 end local ak,al=0,workspace:
GetServerTimeNow()local am=(I and I.dailyWeekOf)and I.dailyWeekOf(al)or 0 for an
,ao in pairs(J.getAll())do if ah[an]and Q.selectedMerchants[an]and J.isOpen(ao,
al)then local ap=(af.Items and af.Items[ao.currencyId])or 0 for aq,ar in ipairs(
ao.offers or{})do if(not aj or Q.selectedMerchantItems[ar.itemId])and J.
isOfferUnlocked(ar,af.ClearedBosses or{})then local as,at=getOfferPurchaseCap(an
,ar,af,am)local au=math.clamp(math.floor(tonumber(Q.merchantItemQtys and Q.
merchantItemQtys[ar.itemId])or 0),0,math.max(as,1))local av=(J.getTotalPrice and
J.getTotalPrice(ar,at))or(ar.price or 999999)if av>0 and ap>=av and as>=at then
local aw=math.min(math.floor(ap/av),math.floor(as/at))local U=(au>0)and math.
min(aw,math.floor(au/at))or aw local V=U*at if V>0 then local W,X=pcall(function
()return ad:InvokeServer(an,aq,V)end)if W and X==true then ak=ak+V ap=ap-(U*av)
end end end end end end end if ab and(ak>0 or ac)then ab.Text=ak>0 and(
'  Merchants: Bought '..ak..'x')or'  Merchants: Nothing affordable'end return ak
end local function runAutoClaimRewards(ab,ac)local ad,af=c:FindFirstChild
'Network',getDataSnapshot()if not ad or not af then return 0 end local ah,ai=0,Q
.rewardSources local function inv(aj,...)local ak=ad:FindFirstChild(aj)if ak and
ak:IsA'RemoteFunction'then local al={...}local am,an=pcall(function()return ak:
InvokeServer(table.unpack(al))end)if am and(an==true or(type(an)=='number'and an
>0))then ah=ah+1 return true end end return false end if ai.daily_bonus and af.
DailyBonusClaimed==false then inv'ClaimDailyBonus'end if ai.holiday_calendar
then inv'OpenAdventGift'end if ai.milestones then inv'ClaimAllMilestones'end if
ai.season_pass then inv'ClaimAllSeasonPass'if af.SeasonPass and type(af.
SeasonPass.repeatables)=='table'then for aj in pairs(af.SeasonPass.repeatables)
do inv('ClaimSeasonRepeatable',aj)end end end if ai.countdown_pack and af.
CountdownPack and next(af.CountdownPack)~=nil then local aj=ad:FindFirstChild
'CountdownPack_Claim'if aj and aj:IsA'RemoteEvent'then pcall(function()aj:
FireServer()end)ah=ah+1 end end if ai.free_store and af.FreeClaims then for aj,
ak in pairs(af.FreeClaims)do if ak==true and not(af.PurchasedPacks and af.
PurchasedPacks[aj])then inv('ClaimFreeProduct',aj)end end end if ai.discoveries
then inv'ClaimAllDiscoveries'end if ai.gifts and af.Gifts then for aj in pairs(
af.Gifts)do inv('ClaimGift',aj)end end if ab and(ah>0 or ac)then ab.Text=ah>0
and('  Rewards: Claimed '..ah..'!')or'  Rewards: None ready'end return ah end
local function redeemCodesBatch(ab,ac,ad)if not ab or ab==''then if ad then ad.
Text='Enter codes first'end return end local af=c:FindFirstChild'Network'and c.
Network:FindFirstChild'RedeemCode'if not af then if ad then ad.Text=
'RedeemCode remote missing'end return end local ah,ai,aj={},0,0 for ak in ab:
gmatch'[^%s,;]+'do table.insert(ah,ak)end for ak,al in ipairs(ah)do local am,an=
pcall(function()return af:InvokeServer(al)end)if am and(an==true or an=='ok'or
an=='success'or an=='redeemed')then ai=ai+1 else aj=aj+1 end task.wait(0.25)end
local ak=string.format('Redeemed %d / Failed %d (Total %d)',ai,aj,#ah)if ad then
ad.Text=ak end if ac then ac.Text='  Codes: '..ak end end local ab={defeat=true,
kill=true,slay=true,collect=true,gather=true,from=true,an=true,a=true,the=true,
of=true,['in']=true,gems=true,coins=true,drops=true,enemies=true,mobs=true,find=
true,repair=true,talk=true,speak=true,meet=true,visit=true,complete=true,clear=
true,stage=true,boss=true,turn=true,claim=true,['return']=true,orders=true,notes
=true}local function extractKeywords(ac)local ad={}local af=ac:lower():gsub(
'<[^>]+>',' '):gsub('%d+/%d+',' '):gsub('[^%a%d%s]',' ')for ah in af:gmatch'%S+'
do if#ah>=3 and not ab[ah]then ad[ah]=true if ah:sub(-1)=='s'and#ah>3 then ad[ah
:sub(1,-2)]=true end end end return ad end local function classifyObjective(ac)
local ad,af=ac:match'(%d+)%s*/%s*(%d+)'local ah=ac:lower()if(ad and af and
tonumber(ad)>=tonumber(af))or ah:find'turn in'or ah:find'claim'or ah:find
'completed'or ah:find'ready'then return'turn_in'end if ah:find'repair'or ah:find
'fix'then return'repair'elseif ah:find'level up'or ah:find'feed'or ah:find
'fruit'then return'feed'elseif ah:find'equip'then return'equip'elseif ah:find
'talk'or ah:find'speak'or ah:find'meet'or ah:find'visit'or ah:find'return to'
then return'meet_npc'elseif ah:find'find'or ah:find'search'or ah:find'inspect'or
ah:find'locate'or ah:find'seals'or ah:find'map piece'then return'find'elseif ah:
find'stage'or ah:find'raid'or ah:find'defense'or ah:find'dungeon'or ah:find
'wave'or ah:find'chase'or ah:find'corner'or ah:find'rescue'or ah:find'drill'then
return'stage'elseif ah:find'boss'or ah:find'emperor'or ah:find'portal'then
return'boss'end return'combat'end local function isQuestAllowedByFilter(ac)if
next(Q.selectedQuestlines)==nil then return true end local ad,af={},{}local ah=
workspace:FindFirstChild'Maps'for ai,aj in pairs(Q.selectedQuestlines)do if aj
then local ak,al=tostring(ai):match'^([^:]+):(.+)$'if ak and al then af[ak]=true
ad[al:lower()]=true local am=ah and ah:FindFirstChild(ak)local an=am and(am:
FindFirstChild'NPCs'or am:FindFirstChild'Npcs')local ao=an and an:
FindFirstChild(al)local ap=ao and ao:GetAttribute'NpcId'if ap then ad[tostring(
ap):lower()]=true end else ad[tostring(ai):lower()]=true end end end if I and I.
giverOf then local ai,aj=pcall(I.giverOf,ac)if ai and aj and ad[tostring(aj):
lower()]then return true end end if I and I.getAllLines then local ai,aj=pcall(I
.getAllLines)if ai and type(aj)=='table'then for ak,al in ipairs(aj)do if type(
al.quests)=='table'then local am=false for an,ao in ipairs(al.quests)do if ao==
ac then am=true break end end if am then if al.defaultGiver and ad[tostring(al.
defaultGiver):lower()]then return true end if type(al.givers)=='table'then for
an,ao in ipairs(al.givers)do if ad[tostring(ao):lower()]then return true end end
end if al.id and Q.selectedQuestlines[al.id]then return true end end end end end
end return false end local function parseQuestObjectives()local ac,ad={},{}local
af=getDataSnapshot()local ah=resolveWorldName(Q.questMap)if af and af.
QuestProgress and I and I.getQuest and D then local ai=D.contextOf and D.
contextOf(af)for aj in pairs(af.QuestProgress)do if not isQuestAllowedByFilter(
aj)then continue end local ak=((I.isDailyId and I.isDailyId(aj))or tostring(aj):
lower():find'daily')~=nil if ak and not Q.includeDailyQuests then continue end
local al=((I.isWeeklyId and I.isWeeklyId(aj))or tostring(aj):lower():find
'weekly')~=nil if al and not Q.includeWeeklyQuests then continue end local am,an
=pcall(I.worldOf,aj)if ah~='All'and am and an and an~=ah then continue end local
ao=ai and D.getQuestState and D.getQuestState(aj,ai)if ao=='ready'or ao==
'ready_to_claim'or ao=='complete'or ao=='claimable'then local ap,aq=pcall(I.
getQuest,aj)local ar=extractKeywords(aq and aq.displayName or aj)table.insert(ac
,{questId=aj,isDaily=ak,heading=(aq and aq.displayName)or aj,headingKeywords=ar,
text='Turn in '..aj,kind='turn_in',keywords=ar})elseif ao=='in_progress'or not
ao then local ap,aq=pcall(I.getQuest,aj)if ap and type(aq)=='table'and type(aq.
objectives)=='table'then local ar=af.QuestProgress[aj]for as,at in ipairs(aq.
objectives)do local au=(ar and ar.counts and ar.counts[as])or 0 if au>=(at.
target or 1)then continue end local av=tostring(at.kind or'')local aw=(av==
'kill'or av=='collect')and'combat'or(av=='meet'and'meet_npc'or(av=='mission'and
'stage'or av))local U={}if at.enemyId then U[tostring(at.enemyId):lower()]=true
end if at.npcId then U[tostring(at.npcId):lower()]=true end if at.flagId then
local V=tostring(at.flagId):lower()U[V]=true local W=V:gsub('^[^_]+_','')if W~=
''and W~=V then U[W]=true end for X in pairs(extractKeywords(V:gsub('_',' ')))do
U[X]=true end end if type(at.questItemIds)=='table'then for V,W in ipairs(at.
questItemIds)do U[tostring(W):lower()]=true end end if at.goal then for V in
pairs(extractKeywords(at.goal))do U[V]=true end end if next(U)==nil and aq.
displayName then U=extractKeywords(aq.displayName)end for V in pairs(U)do ad[V]=
true end table.insert(ac,{questId=aj,isDaily=ak,heading=aq.displayName or aj,
headingKeywords=extractKeywords(aq.displayName or''),text=at.goal or aq.
displayName or aj,kind=aw,keywords=U,rawObjective=at,worldId=an,anyWorldMob=(av
=='kill'and at.enemyId==nil)})end end end end end if#ac>0 or next(Q.
selectedQuestlines)~=nil then return ac,ad end local ai=k:FindFirstChild'HUD'
local aj=ai and ai:FindFirstChild'QuestTracker'and ai.QuestTracker:
FindFirstChild'Rows'if not aj then return ac,ad end for ak,al in ipairs(aj:
GetChildren())do if al:IsA'GuiObject'and al.Visible then local am=al.Name if not
isQuestAllowedByFilter(am)then continue end local an=((I and I.isDailyId and I.
isDailyId(am))or am:lower():find'daily')~=nil if an and not Q.includeDailyQuests
then continue end local ao,ap='',al:FindFirstChild'Lines'local aq=ap and ap:
FindFirstChild'Kicker'and ap.Kicker:FindFirstChild'Heading'and ap.Kicker.Heading
:FindFirstChild'Text'if aq and aq:IsA'TextLabel'then ao=aq.Text:gsub('<[^>]+>',
'')end local ar=ap and ap:FindFirstChild'ActionRow'and ap.ActionRow:
FindFirstChild'Action'and ap.ActionRow.Action:FindFirstChild'Button'for as,at in
ipairs(al:GetDescendants())do if at:IsA'TextLabel'and at.Name=='Text'and at.
Parent and at.Parent.Name=='Line'and at.Text~=''then local au=at.Text:gsub(
'<[^>]+>','')local av=at.Parent:FindFirstChild'Action'and at.Parent.Action:
FindFirstChild'Button'local aw=extractKeywords(au)for U in pairs(aw)do ad[U]=
true end table.insert(ac,{questId=am,isDaily=an,heading=ao,headingKeywords=
extractKeywords(ao),text=au,kind=classifyObjective(au),keywords=aw,actionBtn=av
or ar})end end end end return ac,ad end local function 
autoClaimFinishedQuestsAction()local ac,ad=getDataSnapshot(),c:FindFirstChild
'Network'local af=ad and ad:FindFirstChild'ClaimQuest'if not ac or not D or not
I or not af then return 0 end local ah,ai=D.contextOf(ac),0 for aj in pairs(ac.
QuestProgress or{})do local ak=(I.isDailyId and I.isDailyId(aj))or tostring(aj):
lower():find'daily'local al=(I.isWeeklyId and I.isWeeklyId(aj))or tostring(aj):
lower():find'weekly'if(not ak or Q.includeDailyQuests)and(not al or Q.
includeWeeklyQuests)and D.getQuestState then local am=D.getQuestState(aj,ah)if
am=='ready'or am=='ready_to_claim'or am=='complete'or am=='claimable'then local
an,ao=pcall(function()return af:InvokeServer(aj)end)if an and ao then ai=ai+1
end end end end return ai end local function scanQuestItemChoices()local ac,ad={
},{}local function add(af)if ad[af]then return end ad[af]=true local ah=af:
GetAttribute'QuestItemId'or af.Name local ai=worldOfInstance(af)or'?'table.
insert(ac,{label=string.format('%s [%s]',tostring(ah),ai),value=af:GetFullName()
,instance=af,worldId=ai})end for af,ah in ipairs(f:GetTagged'QuestItem')do add(
ah)end if workspace:FindFirstChild'Maps'then for af,ah in ipairs(workspace.Maps:
GetDescendants())do if ah:GetAttribute'QuestItemId'~=nil then add(ah)end end end
table.sort(ac,function(af,ah)return af.label<ah.label end)return ac end local 
function getMatchScore(ac,ad)local af,ah=ac:lower(),0 for ai in pairs(ad)do if
af:find(ai,1,true)then ah=ah+1 end end return ah end local function 
findMatchingSpawnCampPositions(ac,ad)local af=workspace:FindFirstChild'Maps'if
not af then return{}end local ah={}for ai,aj in ipairs(af:GetChildren())do if
not ad or ad=='All'or aj.Name==ad then local ak=aj:FindFirstChild'Enemies'if ak
then local al=aj.Name:lower()for am,an in ipairs(ak:GetChildren())do if an:IsA
'BasePart'then local ao=getMatchScore((an.Name..' '..tostring(an:GetAttribute
'CampId'or'')):lower(),ac)if ao>0 then table.insert(ah,{position=an.Position,
campName=an.Name,score=ao+(ac[al]and 1 or 0)})end end end end end end table.
sort(ah,function(ai,aj)return ai.score>aj.score end)return ah end local function 
collectEnemyModels()local ac,ad={},{}local af,ah,ai,aj=scanEcsUnits()for ak in
pairs(af)do if isEnemyAlive(ak)and not ac[ak]then ac[ak]=true table.insert(ad,ak
)end end if next(af)==nil then for ak,al in ipairs(workspace:GetChildren())do if
al:IsA'Model'and not ac[al]and not aj[al]and isEnemyAlive(al)then ac[al]=true
table.insert(ad,al)end end end return ad end local function scanEnemyChoices()
local ac,ad,af=getCharacterParts()local ai,aj,ak=af and af.Position,Q.maxRange,
resolveWorldName(Q.farmWorld)local al={}for am,an in ipairs(collectEnemyModels()
)do if isModelInWorld(an,ak)then local ao=an:FindFirstChild'HumanoidRootPart'or
an.PrimaryPart if not ai or aj==0 or(ao and(ao.Position-ai).Magnitude<=aj)then
al[an.Name]=(al[an.Name]or 0)+1 end end end local am={}for an,ao in pairs(al)do
table.insert(am,{label=string.format('%s (%d)',an,ao),value=an})end table.sort(
am,function(an,ao)return an.value<ao.value end)return am end function Q.
updateSpiritUserRespawnFromMarkers()for ad,af in ipairs(f:GetTagged
'OverworldCampMarker')do local ai=af:GetAttribute'CampId'if ai=='spirit_user'or
af:GetAttribute'BossRespawnAt'~=nil then if af:GetAttribute'CampStanding'==true
then Q.spiritUserRespawnAt=nil else local aj=tonumber(af:GetAttribute
'BossRespawnAt')if aj and aj>0 then Q.spiritUserRespawnAt=aj end end end end end
local function getLiveBossCampWorld()local ad=workspace:FindFirstChild'Maps'for
af,ai in ipairs(f:GetTagged'OverworldCampMarker')do local aj=ai:GetAttribute
'CampId'local ak=(aj=='spirit_user')or(ai:GetAttribute'BossRespawnAt'~=nil)if ak
and ai:GetAttribute'CampStanding'==true then if ad then for al,am in ipairs(ad:
GetChildren())do if ai:IsDescendantOf(am)then return am.Name end end end return
'city'end end return nil end local function findLiveOverworldCampBoss(ad,af)
local ai=af or collectEnemyModels()for aj,ak in ipairs(f:GetTagged
'OverworldCampMarker')do local al=ak:GetAttribute'CampId'local am=(al==
'spirit_user')or(ak:GetAttribute'BossRespawnAt'~=nil)if am and ak:GetAttribute
'CampStanding'==true and(ad=='All'or isModelInWorld(ak,ad))then local an=
findInstancePosition(ak)if an then local ao,ap=55 local aq,ar=15 for as,at in
ipairs(ai)do local au=at:FindFirstChild'HumanoidRootPart'or at.PrimaryPart if au
then local av=(au.Position-an).Magnitude if al and at.Name==al and av<ao then ao
=av ap=at elseif av<aq then aq=av ar=at end end end local as=ap or ar if as then
local at=as:FindFirstChild'HumanoidRootPart'or as.PrimaryPart return as,at and
at.Position or an end end end end return nil,nil end function Q.
getHighestGemCampTarget(ad,af,ai,aj)local ak=tonumber(Q.maxRange)or 0 local al,
am,an=-1,math.huge for ao,ap in ipairs(f:GetTagged'OverworldCampMarker')do if ap
:GetAttribute'CampStanding'~=false and(af=='All'or isModelInWorld(ap,af))then
local aq=findInstancePosition(ap)if aq then local ar=ap:GetAttribute
'PackVariant'if not ar and M and M.getMarkerArchetype then local as,at=pcall(M.
getMarkerArchetype,ap)if as and type(at)=='string'then ar=at end end ar=
tostring(ar or'medium'):lower()local as=(ar=='elite'and 1.2)or(ar=='weak'and 0.8
)or 1 if M and M.killGems then local at,au=pcall(M.killGems,af,ar)if at and
type(au)=='number'and au>0 then as=au end end local at,au,av=0,math.huge for aw,
U in ipairs(ai)do if not aj or Q.selectedEnemies[U.Name]then local V=U:
FindFirstChild'HumanoidRootPart'or U.PrimaryPart if V and(V.Position-aq).
Magnitude<=38 then local W=(V.Position-ad).Magnitude if ak==0 or W<=ak then at=
at+1 if W<au then au=W av=U end end end end end if at>0 and av then local aw=as*
at if aw>al or(aw==al and au<am)then al,am,an=aw,au,av end end end end end
return an,am end local function getBestTarget(ad,af,ai)local aj,ak=Q.maxRange,
resolveWorldName(Q.farmWorld)local al,am=parseQuestObjectives()if af then am=af
end local an,ao=next(am)~=nil,Q.questPriority or(af~=nil)local ap=
collectEnemyModels()if Q.prioritizeOverworldBoss and not af then local aq,ar=
findLiveOverworldCampBoss(Q.huntingMiniBossWorld or ak,ap)if aq and ar then
return aq,(ar-ad).Magnitude,false,nil end end if ao and an then local aq=
findMatchingSpawnCampPositions(am,ak)if#aq>0 then local ar,as=math.huge for at,
au in ipairs(aq)do for av,aw in ipairs(ap)do local U=aw:FindFirstChild
'HumanoidRootPart'or aw.PrimaryPart if U and(U.Position-au.position).Magnitude<=
35 then local V=(U.Position-ad).Magnitude if V<ar then ar=V as=aw end end end
end if as then return as,ar,true,nil end return nil,math.huge,true,aq[1]end end
local aq=next(Q.selectedEnemies)~=nil local ar,as,at,au,av=math.huge,0,math.huge
for aw,U in ipairs(ap)do if isModelInWorld(U,ak)then local V=U:FindFirstChild
'HumanoidRootPart'or U.PrimaryPart local W=(V.Position-ad).Magnitude if aj==0 or
W<=aj then if ao and an then local X=getMatchScore(U.Name,am)if X>0 and(X>as or(
X==as and W<ar))then as=X ar=W au=U end end if(not aq or Q.selectedEnemies[U.
Name])and W<at then at=W av=U end end end end if ao and au then return au,ar,
true,nil end if Q.prioritizeGemCamps and not af then local aw,U=Q.
getHighestGemCampTarget(ad,ak,ap,aq)if aw then return aw,U,false,nil end end if
ai==false then return nil,math.huge,false,nil end if not av and aj>0 then for aw
,U in ipairs(ap)do if isModelInWorld(U,ak)then local V=U:FindFirstChild
'HumanoidRootPart'or U.PrimaryPart if V and(not aq or Q.selectedEnemies[U.Name])
then local W=(V.Position-ad).Magnitude if W<at then at=W av=U end end end end
end return av,at,false,nil end local function leftClickEnemy(ad)end local 
function engageEnemyModel(ad,af)local ai=false if ad and N.world and N.
replicator then local aj,ak,al=scanEcsUnits()if aj[ad]then local am=al[ad]local
an=am and N.replicator.get_server_entity and N.replicator:get_server_entity(am)
if an then local ao=false if N.HostileFocus and N.HostileFocus.resolve then
local ap,aq=pcall(N.HostileFocus.resolve)if ap and aq and aq.packSet and aq.
packSet[am]then ao=true end end local ap=c:FindFirstChild'Network'local aq=ap
and ap:FindFirstChild'EngagePack'if aq then ai=true if(not ao)or(os.clock()-(Q.
lastEngagePackAt or 0))>=1.5 then Q.lastEngagePackAt=os.clock()pcall(function()
aq:FireServer(an)end)end end end end end if(not ai)and Q.autoClick and af then
leftClickEnemy(af)end end function Q.getTargetShieldState()if not N.world or not
N.Components then return'none'end local ad=scanEcsUnits()local af=Q.
currentTarget local ai=af and ad[af]if not ai then local aj,ak,al=
getCharacterParts()local am=65 if al then for an,ao in pairs(ad)do local ap=an
and(an:FindFirstChild'HumanoidRootPart'or an.PrimaryPart)if ap then local aq=(ap
.Position-al.Position).Magnitude if aq<am then am=aq ai=ao end end end end end
if not ai then return'none'end if N.Components.GuardBroken and N.world:has(ai,N.
Components.GuardBroken)then return'broken'end if(N.Components.Guarded and N.
world:has(ai,N.Components.Guarded))or(N.Components.Shielded and N.world:has(ai,N
.Components.Shielded))then return'shielded'end if N.Components.CurrentGuard then
local ak=N.world:get(ai,N.Components.CurrentGuard)local al=N.Components.MaxGuard
and N.world:get(ai,N.Components.MaxGuard)or 0 if type(ak)=='number'and ak>0 then
return'shielded'end if type(al)=='number'and al>0 then return'broken'end end
return'none'end function Q.getTeamCombatNumbers()local ad=Q._srMod or m(n and n:
FindFirstChild'StatResolver')local af=Q._adMod or m(n and n:FindFirstChild
'ActionDefs')Q._srMod,Q._adMod=ad,af local ai,ak={},0 local al=getDataSnapshot()
local am=(al and al.EquippedChampions)or{}local an=(al and al.Champions)or{}for
ao=1,10 do ai[ao]=0 local ap=am[ao]local aq=ap and an[ap]if aq and aq.id and ad
and ad.resolve and x and x.get then local ar,as=pcall(ad.resolve,aq.id,aq)local
at,au=pcall(x.get,aq.id)if ar and type(as)=='table'and ad.resolveBasicPower then
local av,aw=pcall(ad.resolveBasicPower,as,1)if av and type(aw)=='number'then ak=
ak+aw end end if ar and type(as)=='table'and at and type(au)=='table'and au.
actions and af and af.get and ad.resolveAbilityPower then local av=au.actions[2]
or au.actions[1]local aw,U=pcall(af.get,av)if aw and type(U)=='table'and U.
targetEffects then local V=0 for W,X in ipairs(U.targetEffects)do if X.type==
'damage'and type(X.params)=='table'then V=V+(tonumber(X.params.multiplier)or 0)
end end if V>0 then local W,X=pcall(ad.resolveAbilityPower,as,V)if W and type(X)
=='number'then ai[ao]=X end end end end end end return ai,ak end function Q.
getPackRemainingHp()local ad,af,ai=scanEcsUnits()local ak=Q.currentTarget if not
(ak and ad[ak])then local al,am,an=getCharacterParts()local ao=65 if an then for
ap in pairs(ad)do local aq=ap and(ap:FindFirstChild'HumanoidRootPart'or ap.
PrimaryPart)if aq then local ar=(aq.Position-an.Position).Magnitude if ar<ao
then ao=ar ak=ap end end end end end if not ak then return 0,nil end local am=ak
:FindFirstChild'HumanoidRootPart'or ak.PrimaryPart local an=am and am.Position
local ao=ai[ak]local ap=0 for aq,ar in pairs(ad)do local as=(ao~=nil and ai[aq]
==ao)if not as and an then local at=aq and(aq:FindFirstChild'HumanoidRootPart'or
aq.PrimaryPart)if at and(at.Position-an).Magnitude<=40 then as=true end end if
aq==ak or as then local at if N.world and N.Components and N.Components.
CurrentHealth then local au,av=pcall(function()return N.world:get(ar,N.
Components.CurrentHealth)end)if au and type(av)=='number'then at=av end end if
not at then local au=aq:FindFirstChildOfClass'Humanoid'if au then at=au.Health
end end if at and at>0 then ap=ap+at end end end if Q.pendingSkillDmg and Q.
pendingSkillDmg.target==ak and os.clock()<(Q.pendingSkillDmg.expiresAt or 0)then
ap=math.max(0,ap-(Q.pendingSkillDmg.dmg or 0))end return ap,ak end function Q.
selectOptimalSkillSlots(ad)local af,ai=Q.getPackRemainingHp()if af<=0 or not ai
then return{}end local ak,am=Q.getTeamCombatNumbers()local an=Q._crsMod or m(q
and q:FindFirstChild'ClientRosterService')local ao=Q._fuMod or m(c:
FindFirstChild'Packages'and c.Packages:FindFirstChild'Fusion')Q._crsMod,Q._fuMod
=an,ao local ap=(an and an.ActiveRoster and ao and ao.peek)and ao.peek(an.
ActiveRoster)or nil local aq={}for ar=1,10 do if ad[ar]and(ak[ar]or 0)>0 then
local as=true local at=ap and ap[ar]if s and s.IsReady and type(at)=='string'
then local au,av=pcall(s.IsReady,at)if au then as=(av==true)end end if as then
table.insert(aq,{slot=ar,dmg=ak[ar]})end end end if#aq==0 then return{}end local
ar=math.max(0,af-am*(tonumber(Q.smartBudgetBasicHits)or 2))if ar<=0 then return{
}end local as=0 for at,au in ipairs(aq)do as=as+au.dmg end local at={}if as<=ar
then for au,av in ipairs(aq)do at[av.slot]=true end Q.pendingSkillDmg={target=ai
,dmg=as,expiresAt=os.clock()+2.6}return at end local au,av,aw=#aq+1,math.huge,0
local U=#aq local V=bit32.lshift(1,U)-1 for W=1,V do local X,Y=0,0 for Z=1,U do
if bit32.band(W,bit32.lshift(1,Z-1))~=0 then X=X+1 Y=Y+aq[Z].dmg end end if Y>=
ar then local Z=Y-ar if X<au or(X==au and Z<av)then au,av,aw=X,Z,W end end end
local W=0 for X=1,U do if bit32.band(aw,bit32.lshift(1,X-1))~=0 then at[aq[X].
slot]=true W=W+aq[X].dmg end end if W>0 then Q.pendingSkillDmg={target=ai,dmg=W,
expiresAt=os.clock()+2.6}end return at end local function useChampionAbilities()
local ad,af=Q.abilitySlots,'none'if Q.smartCastEnabled then af=Q.
getTargetShieldState()ad=(af=='shielded')and Q.shieldBreakSlots or Q.
shieldBrokenSlots end if Q.smartBudgetCast and af~='shielded'then ad=Q.
selectOptimalSkillSlots(ad)end for ai=1,10 do if ad[ai]then local ak=s and s.
ActivateBySlotIndex and pcall(s.ActivateBySlotIndex,ai)if not ak then local am=P
.SLOT_KEYCODES[ai]if am then pcall(function()e:SendKeyEvent(true,am,false,game)
task.wait(0.02)e:SendKeyEvent(false,am,false,game)end)end end end end end do
local function getStandingChristmasGiftWorlds()local ad={}local af,ai=pcall(
function()local af=c:FindFirstChild'Client'local ai=af and af:FindFirstChild
'services'local ak=ai and ai:FindFirstChild'ClientChristmasGiftState'local am=c:
FindFirstChild'Packages'local an=am and am:FindFirstChild'Fusion'if not ak or
not an then return nil end local ao=require(ak)local ap=require(an)if ao and ao.
Standing and ap and ap.peek then return ap.peek(ao.Standing)end return nil end)
if af and type(ai)=='table'and type(ai.unclaimed)=='table'then for ak,am in
pairs(ai.unclaimed)do if am then ad[ak]=true end end end if type(Q.
christmasGiftArea)=='string'and Q.christmasGiftArea~=''then ad[Q.
christmasGiftArea]=true end return ad end local function isChristmasGiftModel(ad
,af)if not ad or not ad.Parent then return false end if af and not
isModelInWorld(ad,af)then return false end local ai=ad.Name:lower()local ak=
tostring(ad:GetAttribute'CharacterId'or''):lower()return ai:find'christmas_gift'
~=nil or ai:find'christmas gift'~=nil or ak:find'christmas_gift'~=nil or ad:
HasTag'ChristmasGift'end local function findChristmasGiftCampPos(ad)for af,ai in
ipairs(f:GetTagged'OverworldCampMarker')do if ai:IsA'BasePart'then local ak=
tostring(ai:GetAttribute'CampId'or''):lower()local am=ai.Name:lower()if(ak==
'christmas-gift'or ak:find'christmas'or am:find'christmas%-gift'or am:find
'christmas_gift')and isModelInWorld(ai,ad)then return ai.Position end end end
local af=workspace:FindFirstChild'Maps'local ai=af and ad and af:FindFirstChild(
ad)if ai then for ak,am in ipairs(ai:GetChildren())do if am:IsA'BasePart'then
local an=tostring(am:GetAttribute'CampId'or''):lower()local ao=am.Name:lower()if
an=='christmas-gift'or ao:find'christmas%-gift'or ao:find'christmas_gift'then
return am.Position end end end end return nil end local function 
findChristmasGiftTarget(ad,af)local ai=scanEcsUnits()for ak in pairs(ai)do if
isChristmasGiftModel(ak,ad)then local am=ak:FindFirstChild'HumanoidRootPart'or
ak.PrimaryPart or ak:FindFirstChildWhichIsA'BasePart'if am then return ak,am,
true end end end if af then for ak in pairs(ai)do local am=ak:FindFirstChild
'HumanoidRootPart'or ak.PrimaryPart or ak:FindFirstChildWhichIsA'BasePart'if am
and(am.Position-af).Magnitude<=25 then return ak,am,true end end end for ak,am
in ipairs(workspace:GetChildren())do if am:IsA'Model'and not isChampionModel(am)
and isChristmasGiftModel(am,ad)then local an=am:FindFirstChildOfClass'Humanoid'
if not an or an.Health>0 then local ao=am:FindFirstChild'HumanoidRootPart'or am.
PrimaryPart or am:FindFirstChildWhichIsA'BasePart'if ao then return am,ao,false
end end end end return nil,nil,false end function Q.
claimChristmasGiftsInOverworld(ad)local af=getStandingChristmasGiftWorlds()if
next(af)==nil then Q.christmasGiftArea=nil return 0 end local ai=0 for ak in
pairs(af)do if not Q.running or not Q.autoChristmasGifts then break end if Q.
autoWorldTravel and resolveWorldName'Current'~=ak then if ad then pcall(function
()ad.Text='  Traveling to Christmas Gift ('..tostring(ak)..')...'end)end
ensureWorldTravel(ak,ad)task.wait(0.8)end local am=findChristmasGiftCampPos(ak)
local an,ao=findChristmasGiftTarget(ak,am)if not an and am then local ap,aq,ar=
getCharacterParts()if ar then if ad then pcall(function()ad.Text=
'  Moving to Christmas Gift camp ('..tostring(ak)..')...'end)end moveToCFrame(ar
,CFrame.new(am+Vector3.new(0,0,6)),true)for as=1,8 do task.wait(0.3)an,ao=
findChristmasGiftTarget(ak,am)if an then break end end end elseif not an then
task.wait(0.5)an,ao=findChristmasGiftTarget(ak,am)end if an and ao then local aq
=os.clock()while Q.running and Q.autoChristmasGifts and(os.clock()-aq)<25 do
local ar=getStandingChristmasGiftWorlds()if next(ar)~=nil and not ar[ak]then
break end if not an.Parent then break end local as=an:FindFirstChildOfClass
'Humanoid'if as and as.Health<=0 then break end local at,au,av=
getCharacterParts()ao=an:FindFirstChild'HumanoidRootPart'or an.PrimaryPart or an
:FindFirstChildWhichIsA'BasePart'if not av or not ao then break end if ad then
pcall(function()ad.Text='  Collecting Christmas Gift ('..tostring(ak)..')...'end
)end local aw=(av.Position-ao.Position).Magnitude if aw>(Q.engageRange or 18)
then moveToCFrame(av,CFrame.lookAt(ao.Position+Vector3.new(0,0,Q.offsetZ or 6),
ao.Position),false)else cancelActiveTween()engageEnemyModel(an,ao)if Q.
autoAbilities and(os.clock()-Q.lastAbilityTime)>=Q.abilityInterval then Q.
lastAbilityTime=os.clock()useChampionAbilities()end end task.wait(0.25)end
cancelActiveTween()ai=ai+1 if Q.restoreIdentity then Q.restoreIdentity()end end
end Q.christmasGiftArea=nil return ai end end local function scanQuestNPCs(ad)
local af=workspace:FindFirstChild'Maps'if not af then return{}end local ai={}for
ak,am in ipairs(af:GetChildren())do if ad=='All'or am.Name==ad then local an=am:
FindFirstChild'NPCs'or am:FindFirstChild'Npcs'if an then for ao,aq in ipairs(an:
GetChildren())do for ar,as in ipairs(aq:GetDescendants())do if as:IsA
'ProximityPrompt'and(as.ActionText or''):lower():find'talk'then local au=(as.
ObjectText~=''and as.ObjectText)or aq.Name table.insert(ai,{key=am.Name..':'..aq
.Name,mapName=am.Name,npcName=aq.Name,displayName=au,model=aq,prompt=as})break
end end end end end end table.sort(ai,function(ak,am)if ak.mapName~=am.mapName
then return ak.mapName<am.mapName end return ak.displayName<am.displayName end)
return ai end local function scanQuestlineChoices()local ad={}for af,ai in
ipairs(scanQuestNPCs(resolveWorldName(Q.questMap)))do table.insert(ad,{label=
string.format('%s [%s]',ai.displayName,ai.mapName),value=ai.key})end return ad
end local function advanceQuestDialogueUI()for ad=1,6 do local af=false for ai,
ak in ipairs(k:GetChildren())do if ak:IsA'ScreenGui'and ak.Enabled and ak.Name~=
l then local am=ak.Name:lower()if am:find'talk'or am:find'quest'or am:find
'mission'or am:find'scene'or am:find'dialog'then for an,ao in ipairs(ak:
GetDescendants())do if ao:IsA'GuiButton'and ao.Visible then local aq=ao:IsA
'TextButton'and ao.Text:lower()or((ao:FindFirstChildOfClass'TextLabel'and ao:
FindFirstChildOfClass'TextLabel'.Text:lower())or'')if aq:find'accept'or aq:find
'claim'or aq:find'continue'or aq:find'next'or aq:find'start'or aq:find'ok'then
if clickGuiButton(ao)then af=true end end end end end end end if not af then
break end task.wait(0.25)end end local function findBestPromptInWorld(ad,af)
local ai=j:GetAttribute'OverworldWorldId'or'All'local ak=(workspace:
FindFirstChild'Maps'and workspace.Maps:FindFirstChild(ai))or workspace local am,
an=(-1)for ao,aq in ipairs(ak:GetDescendants())do if aq:IsA'ProximityPrompt'and
aq.Enabled then local ar,as=(aq.ActionText or''):lower(),(aq.ObjectText or''):
lower()local au=(aq.Parent and aq.Parent.Name:lower()or'')..' '..((aq.Parent and
aq.Parent.Parent and aq.Parent.Parent.Name:lower())or'')local av=getMatchScore(
ar..' '..as..' '..au,ad)+((af and ar:find(af,1,true))and 3 or 0)if av>am then am
=av an=aq end end end return an,am end local function runAutoGetQuests(ad)if Q.
isDoingQuestAction then return end Q.isDoingQuestAction=true pcall(function()
local af=resolveWorldName(Q.questMap)if Q.questMap=='All'and M and M.
getReleasedWorlds and Q.autoNpcTravel then local ai=c:FindFirstChild'Network'and
c.Network:FindFirstChild'Overworld_Travel'for ak,am in ipairs(M.
getReleasedWorlds())do if ai and ai:IsA'RemoteFunction'then local an,ao=pcall(
function()return ai:InvokeServer(am.id)end)if an and ao~=false then task.wait(
0.8)end end end end local ai=getDataSnapshot()local ak=(ai and ai.ClearedBosses)
or{}local am=(ai and ai.ClaimedQuestlines)or{}local an={hub=true,alien=true,
pirate=ak.alien==true,ninja=ak.pirate==true,city=ak.ninja==true,ant=ak.city==
true}local ao,aq,ar=scanQuestNPCs(af),next(Q.selectedQuestlines)~=nil,{}for as,
au in ipairs(ao)do if(not aq or Q.selectedQuestlines[au.key])and(Q.questMap~=
'All'or an[au.mapName]~=false)then table.insert(ar,au)end end if#ar==0 then if
ad then ad.Text='  Quests: No matching NPCs'end return end local as=c:
FindFirstChild'Network'local au,av=as and as:FindFirstChild'AcceptNpcQuest',as
and as:FindFirstChild'ClaimQuest'local function nextQuestForNpc(aw)if not I or
not I.getAllLines then return nil end local U,V=pcall(I.getAllLines)if not U or
type(V)~='table'then return nil end for W,X in ipairs(V)do local Y=(X.
defaultGiver==aw)if not Y and type(X.givers)=='table'then for Z,_ in ipairs(X.
givers)do if _==aw then Y=true break end end end if Y and type(X.quests)==
'table'then local Z=(am[X.id]or 0)+1 if X.quests[Z]and not(ai and ai.
QuestProgress and ai.QuestProgress[X.quests[Z] ])then return X.quests[Z]end end
end return nil end for aw,U in ipairs(ar)do if not Q.running then break end
local V=U.model and(U.model:GetAttribute'NpcId'or U.npcName)or U.npcName local W
=nextQuestForNpc(V)if W and au and au:IsA'RemoteFunction'then if Q.autoNpcTravel
then ensureWorldTravel(U.mapName,ad)end local X,Y=pcall(function()return au:
InvokeServer(V,W)end)if X and Y then if ad then ad.Text='  Accepted: '..
tostring(W)end task.wait(0.25)if Q.restoreIdentity then Q.restoreIdentity()end
else local Z,_,ax=getCharacterParts()if ax and U.model and U.model.Parent then
if Q.autoNpcTravel then local ay=U.model:GetPivot().Position moveToCFrame(ax,
CFrame.lookAt(ay+Vector3.new(0,0,5),ay),true)task.wait(0.15)end if ad then ad.
Text='  Quests: Talking to '..U.displayName end triggerPrompt(U.prompt)task.
wait(0.35)advanceQuestDialogueUI()if av and av:IsA'RemoteFunction'then pcall(
function()av:InvokeServer(V)end)end pcall(function()au:InvokeServer(V,W)end)task
.wait(0.3)end end end end if ad then ad.Text='  Quests: NPC check complete'end
end)Q.isDoingQuestAction=false end local ad local function 
executeFullQuestObjective(af,ai)local ak,am,an=getCharacterParts()if not an then
return false end local ao=c:FindFirstChild'Network'if af.kind=='turn_in'then ai.
Text='  Quest [Turn In]: '..(af.heading~=''and af.heading or af.text)local aq=ao
and ao:FindFirstChild'ClaimQuest'if af.questId and aq then pcall(function()aq:
InvokeServer(af.questId)end)end if af.actionBtn then clickGuiButton(af.actionBtn
)task.wait(0.4)end local ar,as=0 for au,av in ipairs(scanQuestNPCs(j:
GetAttribute'OverworldWorldId'or'All'))do local aw=getMatchScore(av.displayName
..' '..av.npcName,af.headingKeywords)+getMatchScore(av.displayName..' '..av.
npcName,af.keywords)if aw>ar then ar=aw as=av end end if as then local au=as.
model:GetPivot().Position moveToCFrame(an,CFrame.lookAt(au+Vector3.new(0,0,5),au
),true)task.wait(0.15)triggerPrompt(as.prompt)task.wait(0.35)
advanceQuestDialogueUI()local av,aw=as.model:GetAttribute'NpcId'or as.npcName,ao
and ao:FindFirstChild'AcceptNpcQuest'if aq then pcall(function()aq:InvokeServer(
av)end)end if aw then pcall(function()aw:InvokeServer(av)end)end task.wait(0.4)
return true end elseif af.kind=='equip'then local aq=getDataSnapshot()local ar=
ao and ao:FindFirstChild'SetEquippedChampions'if aq and aq.Champions and ar and
x and x.get then local as for au,av in ipairs{'Nature','Fire','Spark','Water',
'Light','Dark','Normal'}do if af.text:lower():find(av:lower(),1,true)then as=av
break end end if as then local au for av,aw in pairs(aq.Champions)do local ax,ay
=pcall(x.get,aw.id)if ax and ay and ay.element==as then au=av break end end if
au then local av=table.clone(aq.EquippedChampions or{})local aw=false for ax,ay
in ipairs(av)do if ay==au then aw=true break end end if not aw then if#av>0 then
av[#av]=au else av[1]=au end ar:FireServer(av)if ai then ai.Text=
'  Quest [Equip]: '..as end task.wait(0.4)return true end end end end elseif af.
kind=='feed'then local aq=getDataSnapshot()local ar=(aq and aq.Items)or{}local
as,au=math.huge for av,aw in ipairs((aq and aq.EquippedChampions)or{})do local
ax=aq.Champions and aq.Champions[aw]local ay=(ax and ax.level)or 1 if ay<as then
as=ay au=aw end end if not au and aq and aq.Champions then for av,aw in pairs(aq
.Champions)do local ax=aw.level or 1 if ax<as then as=ax au=av end end end local
av=ao and ao:FindFirstChild'FeedChampion'if au and av and y and y.isFeedable
then for aw,ax in ipairs(getFruitChoices())do if ax.value~='auto'and(ar[ax.value
]or 0)>0 then if ai then ai.Text='  Quest [Feed]: '..ax.value end local ay,U=
pcall(function()return av:InvokeServer(au,{[ax.value]=1})end)if ay and U and U.
success then task.wait(0.35)return true end end end end elseif af.kind=='repair'
then local aq=I and I.getQuest and I.getQuest(af.questId)local ar=aq and aq.
objectives and aq.objectives[1]and aq.objectives[1].repairId local as=ao and ao:
FindFirstChild'RepairObject'if ar and as then local au,av=pcall(function()return
as:InvokeServer(ar)end)if au and av then task.wait(0.4)return true end end local
au,av=findBestPromptInWorld(af.keywords,'repair')if au and av>0 then local aw=
getPromptPosition(au)if aw then moveToCFrame(an,CFrame.lookAt(aw+Vector3.new(0,0
,5),aw),true)task.wait(0.15)triggerPrompt(au)task.wait(0.5)return true end end
elseif af.kind=='meet_npc'then local aq,ar=0 for as,au in ipairs(scanQuestNPCs(j
:GetAttribute'OverworldWorldId'or'All'))do local av=getMatchScore(au.displayName
..' '..au.npcName,af.keywords)if av>aq then aq=av ar=au end end if ar then local
as=ar.model:GetPivot().Position moveToCFrame(an,CFrame.lookAt(as+Vector3.new(0,0
,5),as),true)task.wait(0.15)triggerPrompt(ar.prompt)local au=ao and ao:
FindFirstChild'MeetNpc'if au then pcall(function()au:FireServer(ar.model:
GetAttribute'NpcId'or ar.npcName)end)end task.wait(0.35)advanceQuestDialogueUI()
return true end elseif af.kind=='find'then local aq=getDataSnapshot()local ar=aq
and D and D.contextOf and D.contextOf(aq)local as={}if af.rawObjective and type(
af.rawObjective.questItemIds)=='table'then for au,av in ipairs(af.rawObjective.
questItemIds)do as[tostring(av)]=true end end for au,av in ipairs(f:GetTagged
'QuestItem')do local aw=tostring(av:GetAttribute'QuestItemId'or av.Name)local ax
=(next(as)~=nil and as[aw])or(getMatchScore(aw,af.keywords)>0)local ay=ar and af
.questId and D.spotFound and D.spotFound(af.questId,aw,ar)if ax and not ay then
local U=findInstancePosition(av)if U then moveToCFrame(an,CFrame.lookAt(U+
Vector3.new(0,0,4),U),true)task.wait(0.15)for V,W in ipairs(av:GetDescendants())
do if W:IsA'ProximityPrompt'and W.Enabled then triggerPrompt(W)end end local V=
ao and ao:FindFirstChild'FindQuestItem'local W=false if V then local X,Y=false,
false if af.questId then X,Y=pcall(function()return V:InvokeServer(af.questId)
end)end if X and Y then W=true else local _,az=pcall(function()return V:
InvokeServer(aw)end)if _ and az then W=true end end end if W then task.wait(0.3)
return true end local az=getBestTarget(U,nil,true)if az then local X=az:
FindFirstChild'HumanoidRootPart'or az.PrimaryPart if X and(X.Position-U).
Magnitude<=65 then engageEnemyModel(az,X)if Q.autoAbilities and(os.clock()-Q.
lastAbilityTime)>=Q.abilityInterval then Q.lastAbilityTime=os.clock()
useChampionAbilities()end task.wait(0.25)if Q.restoreIdentity then Q.
restoreIdentity()end return true end end end end end local au,av=
findBestPromptInWorld(af.keywords,nil)if au and av>0 then local aw=
getPromptPosition(au)if aw then moveToCFrame(an,CFrame.lookAt(aw+Vector3.new(0,0
,4),aw),true)task.wait(0.15)triggerPrompt(au)task.wait(0.4)return true end
elseif af.actionBtn then clickGuiButton(af.actionBtn)task.wait(1)return true end
elseif af.kind=='flag'then if af.worldId and Q.autoNpcTravel then
ensureWorldTravel(af.worldId,ai)end local aq=af.rawObjective and af.rawObjective
.flagId local ar=table.clone(af.keywords or{})if aq then local as=tostring(aq):
lower()ar[as]=true local au=as:gsub('^[^_]+_','')if au~=''then ar[au]=true end
if as:find'veil'then ar.veil=true ar.vessel=true ar.veil_vessel=true end end
local as,au,av,aw=getBestTarget(an.Position,ar,false)if as then return false end
if aw then moveToCFrame(an,CFrame.new(aw.position+Vector3.new(0,0,5)),true)task.
wait(0.2)end local ax,ay=findBestPromptInWorld(ar,nil)if ax and ay>0 then local
az=getPromptPosition(ax)if az then moveToCFrame(an,CFrame.lookAt(az+Vector3.new(
0,0,4),az),true)task.wait(0.15)triggerPrompt(ax)task.wait(0.4)return true end
end elseif af.kind=='boss'then local aq=af.worldId or j:GetAttribute
'OverworldWorldId'or'alien'if Q.autoNpcTravel then ensureWorldTravel(aq,ai)end
if getBestTarget(an.Position,af.keywords,false)then return false end local ar=
workspace:FindFirstChild'Maps'and workspace.Maps:FindFirstChild(aq)and workspace
.Maps[aq]:FindFirstChild'BossGate'if ar and ao then local as,av=ao:
FindFirstChild'RepairObject',ao:FindFirstChild'ChallengeBoss'if as then pcall(
function()as:InvokeServer(ar:GetAttribute'RepairId'or(aq..'_boss_portal'))end)
end if av then local aw,ax=pcall(function()return av:InvokeServer(aq)end)if aw
and ax then task.wait(1.2)return true end end end local as,av=
findBestPromptInWorld(af.keywords,'boss')if as and av>0 then local aw=
getPromptPosition(as)if aw then moveToCFrame(an,CFrame.lookAt(aw+Vector3.new(0,0
,5),aw),true)task.wait(0.15)triggerPrompt(as)task.wait(0.5)return true end end
elseif af.kind=='stage'and Q.includeStageQuests then local aq=I and I.getQuest
and I.getQuest(af.questId)local ar=aq and aq.objectives and aq.objectives[1]and
aq.objectives[1].missionId if ar and ao then ad()if u and u.OpenMission then
pcall(u.OpenMission,ar)end if ao:FindFirstChild'Lobby_SetChosenMission'then
pcall(function()ao.Lobby_SetChosenMission:FireServer(ar)end)end task.wait(0.25)
if u and u.SetReady then pcall(u.SetReady,true)elseif ao:FindFirstChild
'Lobby_SetReady'then pcall(function()ao.Lobby_SetReady:FireServer(true)end)end
if ai then ai.Text='  Quest [Stage]: '..tostring(ar)end task.wait(1)return true
elseif af.actionBtn then clickGuiButton(af.actionBtn)task.wait(1)return true end
end return false end local function runOverworldBossCycle(af)if Q.isDoingBossRun
then return end Q.isDoingBossRun=true pcall(function()local ai=resolveWorldName(
Q.bossWorld)if ai=='All'then ai=j:GetAttribute'OverworldWorldId'or'alien'end
local am=workspace:FindFirstChild'Maps'and workspace.Maps:FindFirstChild(ai)and
workspace.Maps[ai]:FindFirstChild'BossGate'if not am then af.Text=
'  Boss: No BossGate in '..ai return end local an,ao for aq,ar in ipairs(am:
GetDescendants())do if ar:IsA'ProximityPrompt'then if ar.Name:lower():find
'repair'or(ar.ActionText or''):lower():find'repair'then an=ar else ao=ar end end
end local aq,ar,as=getCharacterParts()if not as then return end
ensureWorldTravel(ai,af)if Q.autoOpenChest then openEligibleChests(ai,Q.
openKeyChests,af)end if os.clock()<Q.bossCooldownEnd then af.Text=
'  Boss: Cooldown '..formatSeconds(Q.bossCooldownEnd-os.clock())return end if Q.
autoRepairGate and an and an.Enabled then local av=c:FindFirstChild'Network'and
c.Network:FindFirstChild'RepairObject'local aw=am:GetAttribute'RepairId'or(ai..
'_boss_portal')if av then pcall(function()av:InvokeServer(aw)end)end local ax=
getPromptPosition(an)if ax then moveToCFrame(as,CFrame.lookAt(ax+Vector3.new(0,0
,5),ax),true)task.wait(0.15)triggerPrompt(an)task.wait(0.8)end end if Q.
autoChallengeBoss and ao and ao.Enabled then local av=getPromptPosition(ao)if av
then af.Text='  Boss: Challenging...'moveToCFrame(as,CFrame.lookAt(av+Vector3.
new(0,0,5),av),true)task.wait(0.15)local aw=c:FindFirstChild'Network'and c.
Network:FindFirstChild'ChallengeBoss'if aw then pcall(function()aw:InvokeServer(
ai)end)else triggerPrompt(ao)end task.wait(1.5)local ax=getBestTarget(av,
extractKeywords(ao.ActionText or'boss'),false)if not ax then ax=select(1,
findNearestInstanceEnemy(av))end if ax then local ay=false while Q.running and Q
.autoBoss and isEnemyAlive(ax)do local az,U,V=getCharacterParts()local W=ax:
FindFirstChild'HumanoidRootPart'or ax.PrimaryPart if V and W then local X=CFrame
.lookAt((W.CFrame*CFrame.new(0,Q.offsetY,Q.offsetZ)).Position,W.Position)local Y
=(V.Position-W.Position).Magnitude if not ay then moveToCFrame(V,X,false)if Y<=Q
.engageRange or Q.moveMode=='Instant'then cancelActiveTween()engageEnemyModel(ax
,W)ay=true end else af.Text='  Boss: Fighting '..ax.Name engageEnemyModel(ax,W)
if Q.autoAbilities and(os.clock()-Q.lastAbilityTime)>=Q.abilityInterval then Q.
lastAbilityTime=os.clock()useChampionAbilities()end end end task.wait(0.15)end
if Q.autoOpenChest then task.wait(0.8)openEligibleChests(ai,Q.openKeyChests,af)
end end end end end)Q.isDoingBossRun=false end local function getRaidChoices()
local af={{label='Offered (Use Priority)',value='offered'}}if K and K.getBaseIds
then local ai,am=pcall(K.getBaseIds)if ai and type(am)=='table'then for an,ao in
ipairs(am)do local ar=K.getBase and K.getBase(ao)table.insert(af,{label=(ar and
ar.displayName)or ao,value=ao})end end end if#af==0 then for ai,am in ipairs(P.
FALLBACK_RAIDS)do table.insert(af,am)end end return af end local function 
getRaidTierChoices()local af={{label='Intro (Tier 0)',value=0}}for ai=1,15 do
table.insert(af,{label='Tier '..ai,value=ai})end return af end local function 
getStageMissionChoices()local af={}if L and L.getAll then local ai,am=pcall(L.
getAll)if ai and type(am)=='table'then for an,ao in ipairs(am)do table.insert(af
,{label=string.format('%s [%s]',tostring(ao.name or ao.title or ao.id),tostring(
ao.world or ao.worldId or'?')),value=ao.id})end end end if#af==0 then for ai,am
in ipairs(P.FALLBACK_MISSIONS)do table.insert(af,am)end end table.sort(af,
function(ai,am)return ai.label<am.label end)return af end ad=function()Q.
preRunPlaceId,Q.preRunJobId=game.PlaceId,game.JobId local af=(type(
identifyexecutor)=='function'and tostring(identifyexecutor()):lower():find'xeno'
~=nil)Q.preRunIsPrivate=(not af)and(game.PrivateServerId~=''or game.
PrivateServerOwnerId~=0)or false saveConfig()end table.insert(Q.connections,h.
TeleportInitFailed:Connect(function(af,ai,am)if af~=j or not Q.
customReturnPending then return end Q.customReturnPending=false if Q.
returnServerMode=='emptiest'and Q.lastTriedEmptiestId then Q.visitedHopServers[Q
.lastTriedEmptiestId]=true Q.lastTriedEmptiestId=nil Q.lastReturnAttempt=os.
clock()-9 if Q.statusBadge then pcall(function()Q.statusBadge.Text=
'  [Server] Emptiest server full/closed -> Trying next...'end)end return end Q.
customReturnFailed=true Q.customReturnFailedAt=os.clock()Q.pendingPostRunReturn=
false saveConfig()if Q.statusBadge then pcall(function()Q.statusBadge.Text=
[[  [Server] Saved server closed/unreachable -> Lobby fallback]]end)end end))
local function fetchPublicServers(af)local ai=tonumber(af)or game.PlaceId if not
ai or ai<=0 then return{}end Q._srvCache=Q._srvCache or{}local am=Q._srvCache[ai
]if am and(os.clock()-am.at)<15 and#am.list>0 then return am.list end if Q.
_srvRateLimitUntil and os.clock()<Q._srvRateLimitUntil then return am and am.
list or{}end local an=string.format(
[[https://games.roblox.com/v1/games/%d/servers/Public?sortOrder=Asc&excludeFullGames=true&limit=100]]
,ai)local ao,ar local as=request or http_request or(syn and syn.request)or(http
and http.request)or(fluxus and fluxus.request)if type(as)=='function'then local
av,aw=pcall(as,{Url=an,Method='GET'})if av and type(aw)=='table'then ar=
tonumber(aw.StatusCode or aw.Status)if type(aw.Body)=='string'and(not ar or ar<
400)then ao=aw.Body end end end if not ao and ar~=429 then local av,aw=pcall(
function()return game:HttpGet(an)end)if av and type(aw)=='string'and#aw>10 then
ao=aw end end if ar==429 or not ao then Q._srvRateLimitUntil=os.clock()+12
return am and am.list or{}end local av,aw=pcall(i.JSONDecode,i,ao)if not(av and
type(aw)=='table'and type(aw.data)=='table')then return am and am.list or{}end
local ax={}for ay,U in ipairs(aw.data)do if type(U)=='table'and U.id and(U.
playing or 0)<(U.maxPlayers or 999)then table.insert(ax,U)end end table.sort(ax,
function(ay,U)return(ay.playing or 999)<(U.playing or 999)end)Q._srvCache[ai]={
at=os.clock(),list=ax}return ax end local function teleportToEmptiestServer(af,
ai,am)local an=tonumber(af)or 0 if an<=0 then return false end Q.
lastReturnAttempt=os.clock()local ao=fetchPublicServers(an)local ar for as,av in
ipairs(ao)do if av.id~=game.JobId and not Q.visitedHopServers[av.id]then ar=av
break end end if not ar then for as,av in ipairs(ao)do if av.id~=game.JobId then
ar=av break end end end if not ar then return false end if am and an==game.
PlaceId then local as=#a:GetPlayers()if as<=2 or(ar.playing or 999)>=as then Q.
pendingPostRunReturn=false saveConfig()return false end end Q.
lastTriedEmptiestId=ar.id Q.customReturnPending=true Q.customReturnAttemptAt=os.
clock()Q.customReturnFailed=false Q.pendingPostRunReturn=(Q.returnServerMode==
'emptiest')if Q.autoExecuteOnTeleport then queueTeleportReload()end saveConfig()
if ai then pcall(function()ai.Text=string.format(
'  Joining emptiest server (%d players)...',tonumber(ar.playing)or 0)end)end
local as=pcall(function()h:TeleportToPlaceInstance(an,ar.id,j)end)if not as then
Q.customReturnPending=false Q.customReturnFailed=true Q.customReturnFailedAt=os.
clock()saveConfig()return false end return true end local function 
returnToCustomServer(af)if Q.returnServerMode=='lobby'then return false end if Q
.customReturnFailed and(os.clock()-(Q.customReturnFailedAt or 0))<45 then return
false end if Q.customReturnPending then if(os.clock()-(Q.customReturnAttemptAt
or 0))<16 then return true end Q.customReturnPending=false Q.customReturnFailed=
true Q.customReturnFailedAt=os.clock()if Q.returnServerMode~='emptiest'then Q.
pendingPostRunReturn=false end saveConfig()if af then pcall(function()af.Text=
'  [Server] Saved server closed -> Lobby fallback'end)end return false end if(os
.clock()-Q.lastReturnAttempt)<12 then return false end if Q.returnServerMode==
'emptiest'then local ai=workspace:GetAttribute'GamemodeId'or'overworld'if ai==
'overworld'and game.PlaceId>0 then Q.overworldPlaceId=game.PlaceId end local am=
(ai=='overworld')and game.PlaceId or(Q.preRunPlaceId>0 and Q.preRunPlaceId or(Q.
savedServerPlaceId>0 and Q.savedServerPlaceId or(Q.overworldPlaceId or 0)))if am
<=0 then return false end return teleportToEmptiestServer(am,af,ai=='overworld')
end local ai,am=0,''if Q.returnServerMode=='previous'then ai,am=Q.preRunPlaceId,
Q.preRunJobId elseif Q.returnServerMode=='saved'then ai,am=Q.savedServerPlaceId,
Q.savedServerJobId end if ai<=0 or am==''or(ai==game.PlaceId and am==game.JobId)
then return false end Q.lastReturnAttempt=os.clock()Q.customReturnPending=true Q
.customReturnAttemptAt=os.clock()Q.customReturnFailed=false if Q.
autoExecuteOnTeleport then queueTeleportReload()end saveConfig()if af then af.
Text='  Returning to custom server...'end local an=pcall(function()h:
TeleportToPlaceInstance(ai,am,j)end)if not an then Q.customReturnPending=false Q
.customReturnFailed=true Q.customReturnFailedAt=os.clock()Q.pendingPostRunReturn
=false saveConfig()return false end return true end local function 
hopToNextPublicServer(af)if(os.clock()-Q.lastServerHop)<12 then return false end
Q.lastServerHop=os.clock()Q.visitedHopServers[game.JobId]=true if af then pcall(
function()af.Text='  Server Hop: Finding server...'end)end local ai=
fetchPublicServers(game.PlaceId)local am if#ai>0 then local an={}for ao,ar in
ipairs(ai)do if ar.id~=game.JobId and not Q.visitedHopServers[ar.id]then table.
insert(an,ar.id)end end if#an==0 then Q.visitedHopServers={[game.JobId]=true}for
ao,ar in ipairs(ai)do if ar.id~=game.JobId then table.insert(an,ar.id)end end
end if#an>0 then am=an[math.random(1,math.min(#an,10))]end end if Q.
autoExecuteOnTeleport then queueTeleportReload()end saveConfig()if am then if af
then pcall(function()af.Text='  Server Hop: Teleporting...'end)end pcall(
function()h:TeleportToPlaceInstance(game.PlaceId,am,j)end)else if af then pcall(
function()af.Text='  Server Hop: Random Teleport...'end)end pcall(function()h:
Teleport(game.PlaceId,j)end)end return true end local function 
findNearestInstanceEnemy(af,ai)local am=scanEcsUnits()local an,ao,ar,as=math.
huge,math.huge for av in pairs(am)do if av.Parent and isEnemyAlive(av)then local
aw=av:FindFirstChild'HumanoidRootPart'or av.PrimaryPart if aw then local ax=(aw.
Position-af).Magnitude if ai and av.Name:lower():find'weeping_bud'then if ax<ao
then ao=ax as=av end else if ax<an then an=ax ar=av end end end end end if ar
then return ar,an end if ai and as then return as,ao end local av=os.clock()
local aw=Q.cachedInstanceEnemies if not aw or(av-(Q.lastInstanceFallbackScanAt
or 0))>=0.6 then Q.lastInstanceFallbackScanAt=av aw={}local ax=workspace:
FindFirstChild'Maps'local ay=ax and{workspace:GetChildren(),ax:GetDescendants()}
or{workspace:GetChildren()}for U,V in ipairs(ay)do for W,X in ipairs(V)do if X:
IsA'Model'and isEnemyAlive(X)then table.insert(aw,X)end end end Q.
cachedInstanceEnemies=aw end for ax,ay in ipairs(aw)do if ay.Parent and
isEnemyAlive(ay)then local U=ay:FindFirstChild'HumanoidRootPart'or ay.
PrimaryPart if U then local V=(U.Position-af).Magnitude if ai and ay.Name:lower(
):find'weeping_bud'then if V<ao then ao=V as=ay end else if V<an then an=V ar=ay
end end end end end if ar then return ar,an end return as,ao end local function 
engageWaveEnemy(af,ai,am)local an,ao,ar=getCharacterParts()if not ar or not af
then return end local as=af:FindFirstChild'HumanoidRootPart'or af.PrimaryPart if
not as then return end local av=CFrame.lookAt((as.CFrame*CFrame.new(0,Q.offsetY,
Q.offsetZ)).Position,as.Position)local aw=(ar.Position-as.Position).Magnitude if
aw>Q.engageRange then moveToCFrame(ar,av,false)end if aw<=Q.engageRange or Q.
moveMode=='Instant'then cancelActiveTween()engageEnemyModel(af,as)if Q.
autoAbilities and(os.clock()-Q.lastAbilityTime)>=Q.abilityInterval then Q.
lastAbilityTime=os.clock()useChampionAbilities()end else engageEnemyModel(af,as)
end if ai then pcall(function()ai.Text=string.format('  %s %s (%.1f)',am,
tostring(af and af.Name or'?'),aw or 0)end)end end local function 
handleRaidIntermission(af)local ai=m(c:FindFirstChild'Packages'and c.Packages:
FindFirstChild'Fusion')local am=m(q and q:FindFirstChild'ClientUIService'and q.
ClientUIService:FindFirstChild'UIGlobals')local ao=(ai and ai.peek and am and am
.RaidIntermission)and ai.peek(am.RaidIntermission)or nil local ar=j:GetAttribute
'RaidIntermission'local as,av if type(ao)=='table'and next(ao)~=nil then as=ao
av=tostring(as.nextStage or as.stage or as.startedAt or#((as.cards or as.options
or as.choices)or{}))elseif type(ao)=='string'and ao~=''then local aw,ax=pcall(i.
JSONDecode,i,ao)if aw and type(ax)=='table'then as=ax av=tostring(as.nextStage
or as.stage or as.startedAt or ao)end elseif type(ar)=='string'and ar~=''then
local aw,ax=pcall(i.JSONDecode,i,ar)if aw and type(ax)=='table'then as=ax av=
tostring(as.nextStage or as.stage or as.startedAt or ar)end end if not as then
return false end local aw=c:FindFirstChild'Network'local ax=tostring(j.UserId)
local ay=(Q.lastIntermissionVoted==av)or(type(as.votes)=='table'and as.votes[ax]
~=nil)or(as.chosen~=nil)local U=(type(as.ready)=='table'and as.ready[ax]==true)
local V=as.cards or as.options or as.choices or{}if not ay and Q.autoVoteBoons
and#V>0 then local W,X,Y=math.huge,{}for _,aA in ipairs(Q.boonPriority)do X[aA]=
_ end for aA,_ in ipairs(V)do local aB=type(_)=='table'and(_.id or _.boonId or _
.cardId)or _ local aC=X[aB]or 999 if aC<W then W=aC Y=aB end end if Y and aw and
aw:FindFirstChild'Raid_VoteCard'then pcall(function()aw.Raid_VoteCard:
FireServer(Y)end)Q.lastIntermissionVoted=av if af then pcall(function()af.Text=
'  Boon Voted: '..tostring(Y)end)end end end if not U and Q.autoReadyNextStage
and aw and aw:FindFirstChild'Raid_ReadyNextStage'then task.wait(0.2)pcall(
function()aw.Raid_ReadyNextStage:FireServer()end)if af then pcall(function()af.
Text='  Raid: Ready Next Stage'end)end end return true end local function 
skipStageCutscenesStep()local af=c:FindFirstChild'Network'local ai=af and af:
FindFirstChild'StageScene_Continue'local am=false for ao,ar in ipairs(k:
GetChildren())do if ar:IsA'ScreenGui'and ar.Enabled and ar.Name~=l then local as
=ar.Name:lower()if as:find'talk'or as:find'dialogue'or as:find'scene'or as:find
'missiontalk'then local av=false for aw,ax in ipairs(ar:GetChildren())do if ax:
IsA'GuiObject'and ax.Visible then av=true break end end if av then am=true for
aw,ax in ipairs(ar:GetDescendants())do if ax:IsA'GuiButton'and ax.Visible then
clickGuiButton(ax)end end end end end end if am and(os.clock()-Q.
lastCutsceneSkip)>=0.35 then Q.lastCutsceneSkip=os.clock()local ao=m(q and q:
FindFirstChild'ClientDialogueService')if ao and ao.Advance then pcall(ao.Advance
)end if ai then pcall(function()ai:FireServer()end)end end end local function 
handleMatchResultsVote(af,ai,am)local ao=false for ar,as in ipairs(k:
GetChildren())do if as:IsA'ScreenGui'and as.Enabled and as.Name:lower():find
'matchresult'then local av=as:FindFirstChild'MatchResultsRoot'local aw=av and av
:FindFirstChild'MatchResults'if aw and aw:IsA'GuiObject'then if aw.Visible then
ao=true break end else for ax,ay in ipairs(as:GetChildren())do if ay:IsA
'GuiObject'and ay.Visible then ao=true break end end if ao then break end end
end end if not ao and v and v.HasMatchResults and v.MatchOngoing then local ar,
as=pcall(function()local ar=m(c:FindFirstChild'Packages'and c.Packages:
FindFirstChild'Fusion')return ar and ar.peek and ar.peek(v.HasMatchResults)and(
not ar.peek(v.MatchOngoing))end)if ar and as then ao=true end end if not ao then
Q.matchVoteCastAt=0 Q.matchResultSeenAt=0 return false end if v and v.
MatchOngoing then local ar,as=pcall(function()local ar=m(c:FindFirstChild
'Packages'and c.Packages:FindFirstChild'Fusion')return ar and ar.peek and ar.
peek(v.MatchOngoing)end)if ar and as then Q.matchResultSeenAt=0 return false end
end if(Q.matchResultSeenAt or 0)==0 then Q.matchResultSeenAt=os.clock()end local
ar=tonumber(am)or 0 if ar>0 and(os.clock()-Q.matchResultSeenAt)<ar then if af
then pcall(function()af.Text=string.format('  Waiting %.1fs post-raid...',math.
max(0,ar-(os.clock()-Q.matchResultSeenAt)))end)end return true end if(workspace:
GetAttribute'GamemodeId'or'')=='raid'and Q.autoRaid then local as=k and k:
FindFirstChild'MatchResults'local av,aw=false if as then local ax=false for ay,
aA in ipairs(as:GetDescendants())do if aA:IsA'TextLabel'and aA.Visible and type(
aA.Text)=='string'and aA.Text~=''then local aB=aA.Text:lower()if aB:find
'regroup in champion city'then if not(aB:find'retry'or aB:find'next tier'or aB:
find'next world')then av=true else ax=true end end if aB:find'retry %d+:%d+'or
aB:find'next tier %d+:%d+'or aB:find'next %d+:%d+'or aB:find
'raid ready in %d+:%d+'or aB:find'refills in %d+:%d+'then local aC,U,V=aA.Text:
match'(%d+):(%d+):(%d+)'if aC and U and V then aw=tonumber(aC)*3600+tonumber(U)*
60+tonumber(V)else local W,X=aA.Text:match'(%d+):(%d+)'if W and X then aw=
tonumber(W)*60+tonumber(X)end end if aw and aw>0 then break end end end end if
ax then av=false end end local ax=Q.getLiveRaidCooldownSecs and Q.
getLiveRaidCooldownSecs(Q.raidTier)or nil if(not aw or aw<=0)and ax and ax>0
then aw=ax end if aw and aw>0 then Q.raidCooldownEnd=os.clock()+aw Q.
raidCooldownUnixEnd=os.time()+aw if not Q.raidWaitFallbackFarm then saveConfig()
if af then pcall(function()af.Text=string.format(
'  [Raid] Waiting %d:%02d (Stay)',math.floor(aw/60),aw%60)end)end return true
end Q.raidWaitWarped=false Q.pendingPostRunReturn=true if Q.
autoExecuteOnTeleport then queueTeleportReload()end saveConfig()if Q.
returnServerMode~='lobby'and Q.autoReturnPostRun and returnToCustomServer(af)
then return true end if Q.matchVoteCastAt and(os.clock()-Q.matchVoteCastAt)<12
then return true end Q.matchVoteCastAt=os.clock()local ay=c:FindFirstChild
'Network'local aA=ay and ay:FindFirstChild'MatchResults_LeaveRun'if aA then
pcall(function()aA:FireServer()end)end if v and v.RequestLeaveMatch then pcall(v
.RequestLeaveMatch)end local aB=ay and ay:FindFirstChild'MatchResults_SetVote'if
aB then pcall(function()aB:FireServer('lobby',true)end)end if af then pcall(
function()af.Text=string.format(
'  [Raid] CD %d:%02d -> Leaving to Champion City',math.floor(aw/60),aw%60)end)
end return true elseif av then ai='lobby'end end local as=ai or Q.afterMatchVote
or'retry'if as=='lobby'and Q.returnServerMode~='lobby'and Q.autoReturnPostRun
then Q.pendingPostRunReturn=true saveConfig()if returnToCustomServer(af)then
return true end end if Q.matchVoteCastAt and(os.clock()-Q.matchVoteCastAt)<20
then return true end Q.matchVoteCastAt=os.clock()local av=c:FindFirstChild
'Network'and c.Network:FindFirstChild'MatchResults_SetVote'if av then pcall(
function()av:FireServer(as,true)end)elseif v and v.SetVote then pcall(v.SetVote,
as)end if af then pcall(function()af.Text='  Match Vote: '..as end)end return
true end Q.lastResourcesGetDismiss=0 function Q.dismissResourcesGetPopup(af)if(
os.clock()-(Q.lastResourcesGetDismiss or 0))<0.35 then return false end local ai
=k and k:FindFirstChild'ResourcesGet'if not(ai and ai:IsA'ScreenGui'and ai.
Enabled)then return false end local am=ai:FindFirstChild'ResourcesGet'local ao=(
am and am:FindFirstChild'ResourcesGetPopup')or ai:FindFirstChild
'ResourcesGetPopup'local ar=ao and ao:FindFirstChild'Content'if not(ar and ar:
IsA'GuiObject'and ar.Visible)then return false end local as=ar:FindFirstChild
'CloseHitbox'if not(as and as:IsA'GuiButton'and as.Visible and as.Active)then
return false end Q.lastResourcesGetDismiss=os.clock()local av=clickGuiButton(as)
if not av and getconnections then pcall(function()for aw,ax in ipairs(
getconnections(as.Activated))do ax:Fire()av=true end end)end if af then pcall(
function()af.Text='  [Tower] Continued past result popup'end)end return true end
function Q.getLiveRaidCooldownSecs(af,ai)if not(r and r.Fusion and K and K.
allowanceLeft)then return nil end local am=m(c:FindFirstChild'Packages'and c.
Packages:FindFirstChild'Fusion')if not(am and am.peek)then return nil end local
ao,ar=pcall(am.peek,r.Fusion.RaidAllowance)if not ao then return nil end local
as,av=pcall(function()return math.floor(workspace:GetServerTimeNow())end)local
aw=(as and type(av)=='number'and av>0)and av or os.time()local ax=tonumber(af)if
ax~=nil and K.winUsesAllowance then local ay if r.Fusion.HighestRaidTier then
local aA,aB=pcall(am.peek,r.Fusion.HighestRaidTier)if aA then ay=aB end end
local aA,aB=pcall(K.winUsesAllowance,ax,ay)if aA and aB==false then return 0 end
end local ay={}if ai and ai~=''and ai~='offered'then ay[1]=ai else local aA=Q.
getOfferedRaidCandidates and Q.getOfferedRaidCandidates()or{}if#aA>0 then ay=aA
else ay[1]=((Q.raidBaseId~='offered'and Q.raidBaseId~='')and Q.raidBaseId)or
'marines'end end local aA,aB=false for aC,U in ipairs(ay)do local V,W=pcall(K.
allowanceLeft,U,ar,aw)if V and type(W)=='number'then aA=true if W>0 then return
0 end local X,Y=pcall(K.allowanceWait,U,ar,aw)if X and type(Y)=='number'and Y>0
then local _=math.ceil(Y)if not aB or _<aB then aB=_ end end end end if not aA
then return nil end return aB or 0 end function Q.syncRaidCooldown(af)local ai=
m(c:FindFirstChild'Packages'and c.Packages:FindFirstChild'Fusion')if ai and ai.
peek and u and u.CurrentLobby then local am,ao=pcall(ai.peek,u.CurrentLobby)if
am and type(ao)=='table'and type(ao.memberUserIds)=='table'and#ao.memberUserIds>
1 and type(ao.memberRaidReadyAt)=='table'then local ar,as=pcall(function()return
workspace:GetServerTimeNow()end)local av=(ar and type(as)=='number'and as>0)and
as or os.time()for aw,ax in pairs(ao.memberRaidReadyAt)do if type(ax)=='number'
and ax>av then return end end end end local am=Q.getLiveRaidCooldownSecs(Q.
raidTier)if am~=nil then if am<=0 then if(Q.raidCooldownEnd or 0)>os.clock()or(
tonumber(Q.raidCooldownUnixEnd)or 0)>0 then Q.raidCooldownEnd=0 Q.
raidCooldownUnixEnd=0 Q.raidWaitWarped=false if af~=false then saveConfig()end
end elseif(Q.raidCooldownEnd or 0)<=os.clock()then Q.raidCooldownEnd=os.clock()+
am Q.raidCooldownUnixEnd=os.time()+am end end end function Q.
checkRaidWaitFromReasons(af,ai)local am if type(ai)=='table'and type(ai.
memberRaidReadyAt)=='table'then local ao,ar=pcall(function()return workspace:
GetServerTimeNow()end)local as=(ao and type(ar)=='number'and ar>0)and ar or os.
time()for av,aw in pairs(ai.memberRaidReadyAt)do if type(aw)=='number'and aw>as
then local ax=math.ceil(aw-as)if not am or ax>am then am=ax end end end end if
not am and af then local ao=m(n and n:FindFirstChild'PartyRules')local ar=(type(
af)=='table'and(#af>0 or af[1]~=nil))and af or{af}for as,av in ipairs(ar)do
local aw=false if ao and ao.isRaidWaitReason and type(av)=='table'then local ax,
ay=pcall(ao.isRaidWaitReason,av)if ax and ay then aw=true end end local ax=type(
av)=='table'and(type(av.args)=='table'and av.args or(type(av.params)=='table'and
av.params))or nil local ay=(ax and tostring(ax.time or''))or''local aA=type(av)
=='string'and av or(type(av)=='table'and tostring(av.template or av.text or av.
message or''))or''local aB=aA:lower()if aB:find'raid ready in'or aB:find
'refills in'or aB:find'cooldown'or aB:find'unlocks in'then aw=true end if aw
then local aC=(ay~=''and ay)or aA local U,V,W=aC:match'(%d+):(%d+):(%d+)'if U
and V and W then am=tonumber(U)*3600+tonumber(V)*60+tonumber(W)else local X,Y=aC
:match'(%d+):(%d+)'if X and Y then am=tonumber(X)*60+tonumber(Y)else local _=Q.
getLiveRaidCooldownSecs and Q.getLiveRaidCooldownSecs(Q.raidTier)or nil if _ and
_>0 then am=_ end end end if am and am>0 then break end end end end if am and am
>0 then Q.raidCooldownEnd=os.clock()+am Q.raidCooldownUnixEnd=os.time()+am
saveConfig()return true,am end return false end function Q.warpToChampionCity(af
)if Q.raidWaitWarped then return false end Q.raidWaitWarped=true if j:
GetAttribute'OverworldWorldId'=='champion_city'then return false end local ai=t
and t.Warp and pcall(t.Warp,'Summon')if not ai then local am=c:FindFirstChild
'Network'local ao=am and am:FindFirstChild'HubWarp_Request'if ao and ao:IsA
'RemoteFunction'then ai=pcall(function()ao:InvokeServer'Summon'end)end if not ai
then local ar=am and am:FindFirstChild'Overworld_Travel'if ar and ar:IsA
'RemoteFunction'then pcall(function()ar:InvokeServer'champion_city'end)end end
end if af then pcall(function()af.Text='  [Raid] Cooldown -> Champion City'end)
end if Q.restoreIdentity then Q.restoreIdentity()end return true end function Q.
getActivePriorityTask(af)for ai,am in ipairs(Q.taskPriority or{})do if am==
'autoRaid'then if Q.autoRaid and(Q.raidCooldownEnd or 0)<=os.clock()and not(af
and Q.raidNoOfferedMatch and Q.raidWaitFallbackFarm~=false)then return'autoRaid'
end elseif am=='autoStage'then if Q.autoStage or(Q.fullAutoQuest and Q.
includeStageQuests)then return'autoStage'end elseif am=='autoTower'then if Q.
autoTower then return'autoTower'end elseif am=='autoBoss'then if Q.autoBoss and
os.clock()>=(Q.bossCooldownEnd or 0)then return'autoBoss'end elseif am==
'fullAutoQuest'then if Q.fullAutoQuest then return'fullAutoQuest'end elseif am==
'autoFarm'then if Q.autoFarm then return'autoFarm'end end end return nil end
local function stepAutoRaidAndStage(af)local ai=workspace:GetAttribute
'GamemodeId'or'overworld'if Q.autoSkipCutscenes and(ai=='stage'or ai=='raid')
then skipStageCutscenesStep()end if ai=='stage'then if not Q.
pendingPostRunReturn then Q.pendingPostRunReturn=true saveConfig()end end if ai
~='raid'and Q._raidPrevTeamSlot then Q.switchToTeamSlot(Q._raidPrevTeamSlot)Q.
_raidPrevTeamSlot=nil end if ai=='raid'and Q.autoRaid then if(Q.autoOpenChests
or Q.autoOpenChest)and(os.clock()-Q.lastChestCheck)>=1.5 then Q.lastChestCheck=
os.clock()if Q.raidChestSwapTeam and Q.hasEligibleChest('All',Q.openKeyChests)
then if workspace:GetAttribute'RunOver'~=true then if af then pcall(function()af
.Text='  [Raid] Waiting for RunOver before Loot Team swap...'end)end for am=1,18
do if workspace:GetAttribute'RunOver'==true or not Q.running then break end task
.wait(0.15)end end local am=tonumber(Q.raidLootTeamSlot)or 2 local ao=Q.
getActiveTeamSlot()if workspace:GetAttribute'RunOver'==true and ao and ao~=am
then Q._raidPrevTeamSlot=ao if af then pcall(function()af.Text=
'  [Raid] Switching to Loot Team #'..tostring(am)..'...'end)end Q.
switchToTeamSlot(am)for ar=1,12 do if Q.getActiveTeamSlot()==am or not Q.running
then break end task.wait(0.15)end if Q.restoreIdentity then Q.restoreIdentity()
end end openEligibleChests('All',Q.openKeyChests,af)if Q.openKeyChests then task
.wait(0.35)if Q.hasEligibleChest('All',true)then openEligibleChests('All',true,
af)end end if Q._raidPrevTeamSlot then task.wait(0.25)if af then pcall(function(
)af.Text='  [Raid] Restoring Team #'..tostring(Q._raidPrevTeamSlot)..'...'end)
end Q.switchToTeamSlot(Q._raidPrevTeamSlot)for ar=1,10 do if Q.
getActiveTeamSlot()==Q._raidPrevTeamSlot or not Q.running then break end task.
wait(0.15)end Q._raidPrevTeamSlot=nil if Q.restoreIdentity then Q.
restoreIdentity()end end else openEligibleChests('All',Q.openKeyChests,af)if Q.
openKeyChests then task.wait(0.35)if Q.hasEligibleChest('All',true)then
openEligibleChests('All',true,af)end end end end local am=(Q.afterMatchVote==
'next')and'next'or'retry'if handleRaidIntermission(af)then return end if
handleMatchResultsVote(af,am,5)then return end Q.raidCooldownEnd=0 Q.
raidCooldownUnixEnd=0 Q.raidWaitWarped=false if Q.raidAutoEngage then local ao=c
:FindFirstChild'Network'and c.Network:FindFirstChild'Defense_RequestNextWave'if
ao and(os.clock()-Q.lastRaidAction)>=3 then Q.lastRaidAction=os.clock()pcall(
function()ao:FireServer()end)end local ar,as,av=getCharacterParts()if av then
local aw=findNearestInstanceEnemy(av.Position,Q.raidSafeWeepingBud==true)if aw
then if Q.raidSafeWeepingBud and aw.Name:lower():find'weeping_bud'then local ax=
aw:FindFirstChild'HumanoidRootPart'or aw.PrimaryPart if ax then local ay=(av.
Position-ax.Position).Magnitude if ay>45 then local aA=(av.Position-ax.Position)
.Unit local aB=ax.Position+aA*30 moveToCFrame(av,CFrame.lookAt(aB,ax.Position),
false)else cancelActiveTween()end engageEnemyModel(aw,ax)if Q.autoAbilities and(
os.clock()-Q.lastAbilityTime)>=Q.abilityInterval then Q.lastAbilityTime=os.
clock()useChampionAbilities()end if(os.clock()-(Q.lastBudRetreatAt or 0))>=0.35
then Q.lastBudRetreatAt=os.clock()retreatUnits()end if af then pcall(function()
af.Text=string.format('  [Raid] Kiting Weeping Bud (%.1f)',ay)end)end end else
engageWaveEnemy(aw,af,'[Raid]')end end end end return end if ai=='tower'and Q.
autoTower then if Q.towerAutoClaim and Q.dismissResourcesGetPopup(af)then return
end if Q.pendingTowerResult and Q.towerAutoClaim and type(Q.pendingTowerResult)
=='table'and Q.pendingTowerResult.runId then local am=c:FindFirstChild'Network'
and c.Network:FindFirstChild'Tower_Claim'if am then local ao=Q.
pendingTowerResult.runId Q.pendingTowerResult=nil pcall(function()am:
InvokeServer(ao)end)if af then pcall(function()af.Text=
'  [Tower] Claimed floor rewards'end)end task.delay(0.6,function()if Q.running
and Q.towerAutoClaim then Q.dismissResourcesGetPopup(af)end end)end return end
if Q.towerAutoEngage then local am,ao,as=getCharacterParts()if as then local av=
findNearestInstanceEnemy(as.Position)if av then engageWaveEnemy(av,af,'[Tower]')
end end end return end if ai=='stage'and(Q.autoStage or(Q.fullAutoQuest and Q.
includeStageQuests))then local ao=Q.autoStage and nil or'lobby'if
handleMatchResultsVote(af,ao)then return end if Q.stageAutoEngage or Q.
fullAutoQuest then local as,av,aw=getCharacterParts()if aw then local ax=
findNearestInstanceEnemy(aw.Position)if ax then engageWaveEnemy(ax,af,'[Stage]')
end end end return end if ai=='overworld'then if Q.pendingPostRunReturn and Q.
autoReturnPostRun and Q.returnServerMode~='lobby'then if returnToCustomServer(af
)then return end end if(os.clock()-Q.lastRaidAction)<3.5 then return end Q.
lastRaidAction=os.clock()local ao=c:FindFirstChild'Network'local av=m(c:
FindFirstChild'Packages'and c.Packages:FindFirstChild'Fusion')if Q.
syncRaidCooldown then Q.syncRaidCooldown(true)end if Q.autoRaid and Q.
raidWaitFallbackFarm and(Q.raidCooldownEnd or 0)>os.clock()and not Q.
raidWaitWarped then Q.warpToChampionCity(af)end if(Q.raidCooldownEnd or 0)<=os.
clock()then Q.raidWaitWarped=false end local aw=Q.getActivePriorityTask()if aw==
'autoRaid'and Q.autoRaid and(Q.raidAutoStart or true)and ao then if(Q.
raidCooldownEnd or 0)>os.clock()then if af and not Q.autoFarm and not Q.
fullAutoQuest and not Q.autoBoss then local ax=math.max(0,math.ceil(Q.
raidCooldownEnd-os.clock()))pcall(function()af.Text=string.format(
'  [Raid] Cooldown %d:%02d',math.floor(ax/60),ax%60)end)end else local ax,ay=Q.
getOfferedRaidCandidates()if#ax==0 and ay then Q.raidNoOfferedMatch=true if af
and not Q.autoFarm and not Q.fullAutoQuest and not Q.autoBoss then pcall(
function()af.Text='  [Raid] No enabled map offered today'end)end return end Q.
raidNoOfferedMatch=false ad()if#ax==0 then table.insert(ax,'marines')end local
aA,aB,aC=ax[1],false for U,V in ipairs(ax)do aA=V if u and u.SetChosenChallenge
then pcall(u.SetChosenChallenge,V,Q.raidTier)elseif ao:FindFirstChild
'Lobby_SetChosenChallenge'then pcall(function()ao.Lobby_SetChosenChallenge:
FireServer(V,Q.raidTier)end)end task.wait(0.25)if Q.restoreIdentity then Q.
restoreIdentity()end local W=(av and av.peek and u and u.CurrentLobby)and av.
peek(u.CurrentLobby)local X=W and W.memberBlockReasons local Y=Q.
checkRaidWaitFromReasons and Q.checkRaidWaitFromReasons(X,W)if Y then aB=true
local _=Q.raidCooldownEnd or 0 if _>os.clock()and(not aC or _<aC)then aC=_ end
else local _=false if type(X)=='table'then for aD,aE in pairs(X)do if(type(aE)==
'string'and aE~='')or type(aE)=='table'then _=true break end end end if not _
then aB=false break end end end if aB and aC then Q.raidCooldownEnd=aC end if aB
then if u and u.SetReady then pcall(u.SetReady,false)end if ao:FindFirstChild
'Lobby_Leave'then pcall(function()ao.Lobby_Leave:FireServer()end)end if Q.
raidWaitFallbackFarm then Q.warpToChampionCity(af)end if af then local aD=math.
max(0,math.ceil((Q.raidCooldownEnd or 0)-os.clock()))pcall(function()af.Text=
string.format('  [Raid] CD (%d:%02d)%s',math.floor(aD/60),aD%60,Q.
raidWaitFallbackFarm and' -> Champion City'or' (Stay)')end)end return end if u
and u.SetReady then pcall(u.SetReady,true)elseif ao:FindFirstChild
'Lobby_SetReady'then pcall(function()ao.Lobby_SetReady:FireServer(true)end)end
if af then pcall(function()af.Text=string.format('  [Raid] Queuing %s (T%d)',
tostring(aA),Q.raidTier)end)end end elseif aw=='autoStage'and(Q.autoStage or(Q.
fullAutoQuest and Q.includeStageQuests))and(Q.stageAutoStart or Q.autoStage)and
ao then local ax=Q.autoStage and Q.stageMissionId or nil if not ax and I and I.
getQuest then local ay=getDataSnapshot()for aA,aB in pairs((ay and ay.
QuestProgress)or{})do local aC,aD=pcall(I.getQuest,aA)local aE=aC and type(aD)==
'table'and aD.objectives if type(aE)=='table'then for U,V in ipairs(aE)do if V.
kind=='mission'and V.missionId and((aB.counts and aB.counts[U])or 0)<(V.target
or 1)then ax=V.missionId break end end end if not ax and aC and type(aD)==
'table'and I.missionOf then local U,V=pcall(I.missionOf,aD)if U and V and((aB.
counts and aB.counts[1])or 0)<1 then ax=V end end if ax then break end end end
if ax then ad()if u and u.OpenMission then pcall(u.OpenMission,ax)end if ao:
FindFirstChild'Lobby_SetChosenMission'then pcall(function()ao.
Lobby_SetChosenMission:FireServer(ax)end)end task.wait(0.25)if Q.restoreIdentity
then Q.restoreIdentity()end if u and u.SetReady then pcall(u.SetReady,true)
elseif ao:FindFirstChild'Lobby_SetReady'then pcall(function()ao.Lobby_SetReady:
FireServer(true)end)end if af then pcall(function()af.Text='  [Stage] Queuing '
..tostring(ax)end)end end elseif aw=='autoTower'and Q.autoTower and Q.
towerAutoStart and ao then local ax=ao:FindFirstChild'Tower_Start'if ax and(os.
clock()-Q.lastTowerAction)>=4 then Q.lastTowerAction=os.clock()Q.
pendingTowerResult=nil ad()if af then pcall(function()af.Text=
'  [Tower] Starting '..tostring(Q.towerId)end)end pcall(function()ax:
InvokeServer(Q.towerId)end)if Q.restoreIdentity then Q.restoreIdentity()end end
end end end local af={bg=Color3.fromRGB(18,20,27),sidebar=Color3.fromRGB(24,27,
36),card=Color3.fromRGB(30,34,46),control=Color3.fromRGB(44,49,64),controlHover=
Color3.fromRGB(56,63,82),border=Color3.fromRGB(255,255,255),accent=Color3.
fromRGB(10,132,255),accentSoft=Color3.fromRGB(45,156,255),green=Color3.fromRGB(
40,200,64),red=Color3.fromRGB(255,95,87),amber=Color3.fromRGB(254,188,46),purple
=Color3.fromRGB(175,122,255),text=Color3.fromRGB(244,246,252),muted=Color3.
fromRGB(152,162,182)}local function addCorner(ai,ao)Instance.new('UICorner',ai).
CornerRadius=UDim.new(0,ao or 8)return ai end local function addStroke(ai,ao,av)
local aw=Instance.new('UIStroke',ai)aw.Color=ao or af.border aw.Transparency=av
~=nil and av or 0.88 aw.Thickness=1 aw.ApplyStrokeMode=Enum.ApplyStrokeMode.
Border return aw end local function uiTween(ai,ao,av)local aw=b:Create(ai,
TweenInfo.new(ao or 0.14,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),av)aw:
Play()return aw end local function mkLbl(ai,ao,av,aw,ax,ay,aA,aB,aC)local aD=
Instance.new'TextLabel'aD.Position,aD.Size,aD.BackgroundTransparency=ao,av,1 aD.
Text,aD.TextColor3=aw,ax or af.text aD.Font,aD.TextSize=aB or Enum.Font.Gotham,
ay or 11 aD.TextWrapped=aA==true aD.TextXAlignment=aC or Enum.TextXAlignment.
Left aD.TextYAlignment=aA and Enum.TextYAlignment.Top or Enum.TextYAlignment.
Center aD.Parent=ai return aD end local ai=k do local ao,av=pcall(function()
return game:GetService'CoreGui'end)if ao and av then ai=av else local aw,ax=
pcall(function()return gethui and gethui()end)if aw and ax then ai=ax end end
end local ao=Instance.new'ScreenGui'ao.Name=l ao.ResetOnSpawn=false ao.
ZIndexBehavior=Enum.ZIndexBehavior.Sibling if not pcall(function()ao.Parent=ai
end)or not ao.Parent then ao.Parent=k end Q.needsElevatedUi=(ao.Parent~=nil and
not ao:IsDescendantOf(k))local av,aw=664,392 local ax=Instance.new'Frame'ax.Name
='MainFrame'ax.AnchorPoint=Vector2.new(0.5,0.5)ax.Size,ax.Position=UDim2.
fromOffset(av,aw),UDim2.fromScale(0.5,0.5)ax.BackgroundColor3,ax.
BackgroundTransparency,ax.BorderSizePixel,ax.ClipsDescendants,ax.Parent=af.bg,
0.16,0,true,ao addCorner(ax,14)addStroke(ax,af.border,0.84)local ay=Instance.
new('UIScale',ax)do local function updateResponsiveScale()local aA=tonumber(Q.
uiScale)or 0 if aA>0 then ay.Scale=math.clamp(aA,0.5,1.35)return end local aB=
workspace.CurrentCamera local aC=(aB and aB.ViewportSize)or Vector2.new(1280,720
)if aC.X>0 and aC.Y>0 then ay.Scale=math.clamp(math.min((aC.X-20)/av,(aC.Y-20)/
aw,1),0.5,1)end end Q.updateUiScale=updateResponsiveScale updateResponsiveScale(
)if workspace.CurrentCamera then table.insert(Q.connections,workspace.
CurrentCamera:GetPropertyChangedSignal'ViewportSize':Connect(
updateResponsiveScale))end end local aA=Instance.new('TextButton',ao)aA.Name=
'ZckMobileToggle'aA.Size=UDim2.fromOffset(42,42)aA.Position=UDim2.new(0,14,0.5,-
21)aA.BackgroundColor3=af.bg aA.BackgroundTransparency=0.16 aA.Text='Z'aA.
TextColor3=af.accentSoft aA.Font=Enum.Font.GothamBold aA.TextSize=16 aA.
AutoButtonColor=false aA.ZIndex=90 addCorner(aA,12)addStroke(aA,af.accentSoft,
0.45)do local aB=Instance.new('UIGradient',ax)aB.Color=ColorSequence.new(Color3.
fromRGB(32,36,48),Color3.fromRGB(14,16,22))aB.Rotation=135 end local aB=Instance
.new'Frame'aB.Size,aB.BackgroundColor3,aB.BackgroundTransparency,aB.
BorderSizePixel,aB.Parent=UDim2.new(1,0,0,40),Color3.fromRGB(255,255,255),0.96,0
,ax local aC=Instance.new('Frame',aB)aC.Position,aC.Size,aC.BackgroundColor3,aC.
BackgroundTransparency,aC.BorderSizePixel=UDim2.new(0,0,1,-1),UDim2.new(1,0,0,1)
,af.border,0.9,0 local function mkTrafficDot(aD,aE,U)local V=Instance.new
'TextButton'V.Size,V.Position,V.BackgroundColor3,V.Text,V.TextColor3=UDim2.
fromOffset(12,12),UDim2.fromOffset(aD,14),aE,'',Color3.fromRGB(30,18,18)V.Font,V
.TextSize,V.AutoButtonColor,V.Parent=Enum.Font.GothamBold,9,false,aB addCorner(V
,99)addStroke(V,Color3.fromRGB(0,0,0),0.78)V.MouseEnter:Connect(function()V.Text
=U end)V.MouseLeave:Connect(function()V.Text=''end)return V end local aD=
mkTrafficDot(14,af.red,'x')local aE=mkTrafficDot(34,af.amber,'-')local U=
mkTrafficDot(54,af.green,'+')mkLbl(aB,UDim2.fromOffset(78,0),UDim2.fromOffset(
195,40),'Zck Hub | Anime Champions X',af.text,13,false,Enum.Font.GothamBold)
local V do local W=Instance.new('Frame',aB)W.Position,W.Size,W.BackgroundColor3,
W.BackgroundTransparency,W.BorderSizePixel=UDim2.fromOffset(278,8),UDim2.new(1,-
366,0,24),af.control,0.34,0 addCorner(W,99)addStroke(W,af.border,0.88)local X=
Instance.new('Frame',W)X.Position,X.Size,X.BackgroundColor3,X.BorderSizePixel=
UDim2.fromOffset(9,8),UDim2.fromOffset(8,8),af.green,0 addCorner(X,99)V=mkLbl(W,
UDim2.fromOffset(20,0),UDim2.new(1,-26,1,0),'  Idle',af.text,11,false,Enum.Font.
GothamSemibold)end Q.statusBadge=V V.TextTruncate=Enum.TextTruncate.AtEnd
function Q.openItemsBag()local W=m(q and q:FindFirstChild'ClientUIService')local
X=m(q and q:FindFirstChild'ClientUIService'and q.ClientUIService:FindFirstChild
'UIGlobals')local Y=m(c:FindFirstChild'Packages'and c.Packages:FindFirstChild
'Fusion')local _=k and k:FindFirstChild'Inventory'if W and W.Navigate then local
aF=(Y and Y.peek and X and X.CurrentWindowId)and Y.peek(X.CurrentWindowId)or nil
if aF=='Inventory'and W.CloseWindow then pcall(W.CloseWindow,'Inventory')if Q.
restoreIdentity then Q.restoreIdentity()end V.Text='  Items Bag: Closed'else
pcall(W.Navigate,{window='Inventory'})task.delay(0.15,function()local aG=k and k
:FindFirstChild'Inventory'if aG then for aH,aI in ipairs(aG:GetDescendants())do
if aI:IsA'GuiButton'and aI.Visible then local aJ=aI:FindFirstChildWhichIsA(
'TextLabel',true)local aK=(aI:IsA'TextButton'and aI.Text~=''and aI.Text)or(aJ
and aJ.Text)or''if aK:lower():find'item'then clickGuiButton(aI)break end end end
end end)if Q.restoreIdentity then Q.restoreIdentity()end V.Text=
'  Items Bag: Opened'end elseif _ and _:IsA'ScreenGui'then _.Enabled=not _.
Enabled V.Text=_.Enabled and'  Items Bag: Opened'or'  Items Bag: Closed'end end
do local aF=Instance.new('TextButton',aB)aF.Position,aF.Size,aF.BackgroundColor3
,aF.BackgroundTransparency,aF.BorderSizePixel=UDim2.new(1,-80,0,8),UDim2.
fromOffset(68,24),af.accent,0.22,0 aF.Text,aF.TextColor3,aF.Font,aF.TextSize,aF.
AutoButtonColor='Items',af.text,Enum.Font.GothamBold,11,false addCorner(aF,99)
addStroke(aF,af.accentSoft,0.45)aF.MouseButton1Click:Connect(function()task.
spawn(Q.openItemsBag)end)end local aF=Instance.new'Frame'aF.Position,aF.Size,aF.
BackgroundTransparency,aF.Parent=UDim2.fromOffset(0,40),UDim2.new(1,0,1,-40),1,
ax local aG=Instance.new'ScrollingFrame'aG.Position,aG.Size,aG.BackgroundColor3,
aG.BackgroundTransparency,aG.BorderSizePixel=UDim2.fromOffset(10,8),UDim2.new(0,
106,1,-18),af.sidebar,0.28,0 aG.ScrollBarThickness,aG.AutomaticCanvasSize,aG.
CanvasSize,aG.Parent=2,Enum.AutomaticSize.Y,UDim2.fromOffset(0,0),aF addCorner(
aG,10)addStroke(aG,af.border,0.88)do local aH=Instance.new('UIListLayout',aG)aH.
Padding=UDim.new(0,4)aH.SortOrder=Enum.SortOrder.LayoutOrder local aI=Instance.
new('UIPadding',aG)aI.PaddingTop,aI.PaddingBottom,aI.PaddingLeft,aI.PaddingRight
=UDim.new(0,7),UDim.new(0,7),UDim.new(0,7),UDim.new(0,7)end local aH=Instance.
new'Frame'aH.Position,aH.Size,aH.BackgroundTransparency,aH.Parent=UDim2.
fromOffset(126,8),UDim2.new(1,-136,1,-18),1,aF local aI local function 
closeActiveDropdown()if aI then aI:Destroy()aI=nil end end local function 
createCard(aJ,aK,W,X)local Y=Instance.new(X and'ScrollingFrame'or'Frame')Y.
Position,Y.Size,Y.BackgroundColor3,Y.BackgroundTransparency,Y.BorderSizePixel,Y.
Parent=aK,W,af.card,0.3,0,aJ if X then Y.ScrollBarThickness=3 Y.
AutomaticCanvasSize=Enum.AutomaticSize.Y Y.CanvasSize=UDim2.fromOffset(0,0)end
addCorner(Y,10)addStroke(Y,af.border,0.88)return Y end local function 
createToggleRow(aJ,aK,W,X,Y,_,aL)local aM=Y local aN=Instance.new'TextButton'aN.
Position,aN.Size,aN.BackgroundColor3,aN.BackgroundTransparency,aN.Text,aN.
AutoButtonColor,aN.Parent=W,X,af.control,0.24,'',false,aJ addCorner(aN,7)
addStroke(aN,af.border,0.91)local aO=mkLbl(aN,UDim2.fromOffset(10,0),UDim2.new(1
,-48,1,0),aK,af.text,11,false,Enum.Font.GothamSemibold)aO.TextTruncate=Enum.
TextTruncate.AtEnd local aP=Instance.new'Frame'aP.Size,aP.Position,aP.
BorderSizePixel,aP.Parent=UDim2.fromOffset(36,18),UDim2.new(1,-44,0.5,-9),0,aN
addCorner(aP,99)local aQ=Instance.new'Frame'aQ.Size,aQ.BackgroundColor3,aQ.
BorderSizePixel,aQ.Parent=UDim2.fromOffset(14,14),Color3.fromRGB(250,252,255),0,
aP addCorner(aQ,99)local function ref(aR)local aS=aM and(_ or af.green)or Color3
.fromRGB(70,76,94)local aT=aM and UDim2.fromOffset(20,2)or UDim2.fromOffset(2,2)
if aR then uiTween(aP,0.14,{BackgroundColor3=aS})uiTween(aQ,0.14,{Position=aT})
else aP.BackgroundColor3=aS aQ.Position=aT end end ref(false)aN.MouseEnter:
Connect(function()uiTween(aN,0.12,{BackgroundColor3=af.controlHover})end)aN.
MouseLeave:Connect(function()uiTween(aN,0.12,{BackgroundColor3=af.control})end)
aN.MouseButton1Click:Connect(function()aM=not aM ref(true)aL(aM)if Q.
autoExecuteOnTeleport then saveConfig()end end)return{button=aN,setValue=
function(aR)aM=aR ref(true)end}end local function createPrimaryButton(aJ,aK,aL,
aM,aN,aO)local aP=Instance.new'TextButton'aP.Position,aP.Size,aP.
BackgroundColor3,aP.BackgroundTransparency,aP.Text,aP.TextColor3=aL,aM,aN or af.
accent,0.14,aK,Color3.fromRGB(255,255,255)aP.Font,aP.TextSize,aP.AutoButtonColor
,aP.Parent=Enum.Font.GothamBold,11,false,aJ addCorner(aP,7)addStroke(aP,af.
border,0.82)aP.MouseEnter:Connect(function()uiTween(aP,0.12,{
BackgroundTransparency=0.04})end)aP.MouseLeave:Connect(function()uiTween(aP,0.12
,{BackgroundTransparency=0.14})end)if aO then aP.MouseButton1Click:Connect(aO)
end return aP end local function createStateButton(aJ,aK,aL,aM,aN,aO)local aP aP
=createPrimaryButton(aJ,aK..': '..(Q[aN]and'ON'or'OFF'),aL,aM,Q[aN]and af.green
or af.red,function()Q[aN]=not Q[aN]aP.Text=aK..': '..(Q[aN]and'ON'or'OFF')aP.
BackgroundColor3=Q[aN]and af.green or af.red if aO then aO(Q[aN])end if Q.
autoExecuteOnTeleport then saveConfig()end end)return aP end local function 
createDropdown(aJ)local aK=Instance.new'TextButton'aK.Position,aK.Size,aK.
BackgroundColor3,aK.BackgroundTransparency,aK.Text,aK.AutoButtonColor,aK.Parent=
aJ.pos,aJ.size,af.control,0.24,'',false,aJ.parent addCorner(aK,7)addStroke(aK,af
.border,0.9)mkLbl(aK,UDim2.fromOffset(10,0),UDim2.new(0.4,0,1,0),aJ.title,af.
muted,11,false,Enum.Font.GothamSemibold)local aL=mkLbl(aK,UDim2.new(0.4,0,0,0),
UDim2.new(0.6,-24,1,0),aJ.getDisplayText(),af.text,11,false,Enum.Font.GothamBold
,Enum.TextXAlignment.Right)aL.TextTruncate=Enum.TextTruncate.AtEnd mkLbl(aK,
UDim2.new(1,-20,0,0),UDim2.fromOffset(16,aJ.size.Y.Offset),'v',af.muted,11,false
,Enum.Font.GothamBold)local function isSel(aM)if aJ.isSelected then return aJ.
isSelected(aM)end if aJ.setTable then return aJ.setTable[aM]==true end if aJ.
stateKey then return Q[aJ.stateKey]==aM end return false end local function 
doToggle(aM,aN)if aJ.onToggle then aJ.onToggle(aM,aN)elseif aJ.setTable then aJ.
setTable[aM]=not(aJ.setTable[aM]==true)or nil elseif aJ.stateKey then Q[aJ.
stateKey]=aM end end local function updateText()aL.Text=aJ.getDisplayText()end
aK.MouseEnter:Connect(function()uiTween(aK,0.12,{BackgroundColor3=af.
controlHover})end)aK.MouseLeave:Connect(function()uiTween(aK,0.12,{
BackgroundColor3=af.control})end)aK.MouseButton1Click:Connect(function()local aM
=tostring(aJ.title)..'_'..math.floor(aK.AbsolutePosition.X)..'_'..math.floor(aK.
AbsolutePosition.Y)if aI and aI:GetAttribute'Owner'==aM then
closeActiveDropdown()return end closeActiveDropdown()local aN,aO,aP=aJ.getItems(
),aK.AbsolutePosition,aK.AbsoluteSize local aQ,aR=24,aJ.multi and 28 or 0 local
aS=math.min(165,math.max(aQ,#aN*(aQ+3)+6))local aT=aR+aS+4 local W=Instance.new
'Frame'W:SetAttribute('Owner',aM)local X=math.max(aP.X/math.max(ay.Scale,0.5),
220)W.Size=UDim2.fromOffset(X,aT)local Y=Instance.new('UIScale',W)Y.Scale=ay.
Scale local _=(ao.AbsoluteSize and ao.AbsoluteSize.X>0)and ao.AbsoluteSize.X or
1280 local aU=(ao.AbsoluteSize and ao.AbsoluteSize.Y>0)and ao.AbsoluteSize.Y or(
ax.AbsolutePosition.Y+aw+180)W.Position=UDim2.fromOffset(math.clamp(aO.X,8,math.
max(8,_-X*ay.Scale-8)),math.clamp(aO.Y+aP.Y+4,8,math.max(8,aU-aT*ay.Scale-8)))W.
BackgroundColor3,W.BackgroundTransparency,W.BorderSizePixel,W.ZIndex,W.Parent=
Color3.fromRGB(22,25,35),0.08,0,50,ao addCorner(W,9)addStroke(W,af.accentSoft,
0.55)aI=W local aV,aW=2 if aJ.multi then local aX=Instance.new'Frame'aX.Position
,aX.Size,aX.BackgroundTransparency,aX.ZIndex,aX.Parent=UDim2.fromOffset(4,4),
UDim2.new(1,-8,0,22),1,51,W local function mBtn(aY,aZ,a_,a0,a1)local a2=Instance
.new'TextButton'a2.Position,a2.Size,a2.BackgroundColor3,a2.
BackgroundTransparency,a2.Text,a2.TextColor3,a2.Font,a2.TextSize,a2.ZIndex,a2.
Parent=UDim2.new(aZ,0,0,0),UDim2.new(a_,-2,1,0),a0,0.2,aY,af.text,Enum.Font.
GothamSemibold,10,52,aX addCorner(a2,5)a2.MouseButton1Click:Connect(a1)end mBtn(
'Refresh',0,0.34,af.accent,function()aN=aJ.getItems()aW()end)mBtn('Select All',
0.34,0.34,af.control,function()if aJ.onSelectAll then aJ.onSelectAll(aN)elseif
aJ.setTable then for aY,aZ in ipairs(aN)do aJ.setTable[aZ.value]=true end end
updateText()aW()if Q.autoExecuteOnTeleport then saveConfig()end end)mBtn('Clear'
,0.68,0.32,af.control,function()if aJ.onClear then aJ.onClear()elseif aJ.
setTable then table.clear(aJ.setTable)end updateText()aW()if Q.
autoExecuteOnTeleport then saveConfig()end end)aV=30 end local aX=Instance.new
'ScrollingFrame'aX.Position,aX.Size,aX.BackgroundTransparency,aX.BorderSizePixel
,aX.ScrollBarThickness,aX.ZIndex,aX.Parent=UDim2.fromOffset(4,aV),UDim2.new(1,-8
,1,-aV-4),1,0,3,51,W local aY=Instance.new('UIListLayout',aX)aY.Padding,aY.
SortOrder=UDim.new(0,3),Enum.SortOrder.LayoutOrder aW=function()for aZ,a_ in
ipairs(aX:GetChildren())do if a_:IsA'TextButton'or a_:IsA'TextLabel'then a_:
Destroy()end end if#aN==0 then local aZ=mkLbl(aX,UDim2.new(),UDim2.new(1,-4,0,24
),'No items found',af.muted,11)aZ.ZIndex=52 else for aZ,a_ in ipairs(aN)do local
a0=isSel(a_.value)local a1=Instance.new'TextButton'a1.Size,a1.LayoutOrder,a1.
BackgroundColor3,a1.BackgroundTransparency=UDim2.new(1,-6,0,aQ),aZ,a0 and af.
accent or af.control,a0 and 0.24 or 0.36 a1.Text=aJ.multi and string.format(
' %s %s',a0 and'[x]'or'[ ]',a_.label)or('  '..a_.label)a1.TextColor3,a1.Font,a1.
TextSize,a1.TextTruncate,a1.TextXAlignment,a1.ZIndex,a1.Parent=af.text,a0 and
Enum.Font.GothamBold or Enum.Font.Gotham,11,Enum.TextTruncate.AtEnd,Enum.
TextXAlignment.Left,52,aX addCorner(a1,6)a1.MouseButton1Click:Connect(function()
doToggle(a_.value,a_)updateText()if Q.autoExecuteOnTeleport then saveConfig()end
if aJ.multi then aW()else closeActiveDropdown()end end)end end aX.CanvasSize=
UDim2.fromOffset(0,aY.AbsoluteContentSize.Y+4)end aW()end)return{refresh=
updateText}end local aJ,aK,aL={},{},{}local function createTab(aM,aN)local aO=
Instance.new'Frame'aO.Size,aO.BackgroundTransparency,aO.Visible,aO.Parent=UDim2.
new(1,0,1,0),1,(aM==Q.activeTab),aH aJ[aM]=aO local aP=(aM==Q.activeTab)local aQ
=Instance.new'TextButton'aQ.Size,aQ.LayoutOrder,aQ.BackgroundColor3,aQ.
BackgroundTransparency,aQ.Text,aQ.TextColor3,aQ.Font,aQ.TextSize,aQ.
AutoButtonColor,aQ.Parent=UDim2.new(1,0,0,30),aN,aP and af.accent or af.control,
aP and 0.18 or 0.58,aM,aP and af.text or af.muted,aP and Enum.Font.GothamBold or
Enum.Font.GothamSemibold,11,false,aG addCorner(aQ,7)aL[aM]=addStroke(aQ,aP and
af.accentSoft or af.border,aP and 0.55 or 1)aK[aM]=aQ aQ.MouseButton1Click:
Connect(function()closeActiveDropdown()Q.activeTab=aM for aR,aS in pairs(aJ)do
aS.Visible=(aR==aM)end for aR,aS in pairs(aK)do local aT=(aR==aM)uiTween(aS,0.14
,{BackgroundColor3=aT and af.accent or af.control,BackgroundTransparency=aT and
0.18 or 0.58})aS.TextColor3=aT and af.text or af.muted aS.Font=aT and Enum.Font.
GothamBold or Enum.Font.GothamSemibold if aL[aR]then aL[aR].Color=aT and af.
accentSoft or af.border aL[aR].Transparency=aT and 0.55 or 1 end end end)return
aO end createTab('Farm',1)createTab('Quests',2)createTab('World',3)createTab(
'Rewards',4)createTab('Summon',5)createTab('Units',6)createTab('Raids',7)
createTab('Config',8)local function makeSubTabBtn(aM,aN,aO,aP,aQ,aR,aS,aT,aU,aV)
local aW=Instance.new'Frame'aW.Position,aW.Size,aW.BackgroundTransparency,aW.
Visible,aW.Parent=UDim2.fromOffset(0,32),UDim2.new(1,0,1,-32),1,(aQ==aU),aN aP[
aQ]=aW local aX=1/aT local aY=(aQ==aU)local aZ=Instance.new'TextButton'aZ.
Position,aZ.Size,aZ.BackgroundColor3,aZ.BackgroundTransparency,aZ.Text,aZ.
TextColor3,aZ.Font,aZ.TextSize,aZ.AutoButtonColor,aZ.Parent=UDim2.new((aS-1)*aX,
aS>1 and 2 or 0,0,0),UDim2.new(aX,(aS>1 and aS<aT)and-4 or-2,1,0),aY and af.
accent or af.card,aY and 0.18 or 0.36,aR,aY and af.text or af.muted,Enum.Font.
GothamBold,11,false,aM addCorner(aZ,7)addStroke(aZ,af.border,0.89)aO[aQ]=aZ aZ.
MouseButton1Click:Connect(function()closeActiveDropdown()for a_,a0 in pairs(aP)
do a0.Visible=(a_==aQ)end for a_,a0 in pairs(aO)do local a1=(a_==aQ)uiTween(a0,
0.14,{BackgroundColor3=a1 and af.accent or af.card,BackgroundTransparency=a1 and
0.18 or 0.36})a0.TextColor3=a1 and af.text or af.muted end if aV then aV(aQ)end
end)return aW end local aM={}do local aN=Instance.new('Frame',aJ.Farm)aN.Size,aN
.BackgroundTransparency=UDim2.new(1,0,0,28),1 local aO,aP={},{}if Q.farmSubTab~=
'Combat'and Q.farmSubTab~='Boss'then Q.farmSubTab='Combat'end local aQ=
makeSubTabBtn(aN,aJ.Farm,aP,aO,'Combat','Mob Farm & Abilities',1,2,Q.farmSubTab,
function(aQ)Q.farmSubTab=aQ end)local aR=makeSubTabBtn(aN,aJ.Farm,aP,aO,'Boss',
'Boss & Safe Chests',2,2,Q.farmSubTab,function(aR)Q.farmSubTab=aR end)local aS,
aT=createCard(aQ,UDim2.fromOffset(0,0),UDim2.new(0.5,-4,1,0),true),createCard(aQ
,UDim2.new(0.5,4,0,0),UDim2.new(0.5,-4,1,0),true)createStateButton(aS,
'Auto Farm',UDim2.fromOffset(8,8),UDim2.new(1,-16,0,32),'autoFarm',function(aU)
if not aU then cancelActiveTween()Q.currentTarget=nil Q.clickedTarget=nil
retreatUnits()V.Text='  Idle'end end)aM.enemyDropdown=createDropdown{parent=aS,
title='Enemies',pos=UDim2.fromOffset(8,46),size=UDim2.new(1,-16,0,28),multi=true
,setTable=Q.selectedEnemies,getItems=scanEnemyChoices,getDisplayText=function()
local aU=0 for aV in pairs(Q.selectedEnemies)do aU=aU+1 end return aU==0 and
'None'or(aU..' selected')end}aM.farmWorldDropdown=createDropdown{parent=aS,title
='World',pos=UDim2.fromOffset(8,80),size=UDim2.new(1,-16,0,28),multi=false,
stateKey='farmWorld',getItems=getWorldChoices,getDisplayText=function()return Q.
farmWorld=='Current'and('Current ('..resolveWorldName'Current'..')')or Q.
farmWorld end}createDropdown{parent=aS,title='Nearest',pos=UDim2.fromOffset(8,
114),size=UDim2.new(1,-16,0,28),multi=false,stateKey='maxRange',getItems=
function()return P.RANGE end,getDisplayText=function()return Q.maxRange>0 and(
'<= '..Q.maxRange)or'Unlimited'end}createDropdown{parent=aS,title='Move',pos=
UDim2.fromOffset(8,148),size=UDim2.new(1,-16,0,28),multi=false,stateKey=
'moveMode',getItems=function()return P.MOVE end,getDisplayText=function()return
Q.moveMode=='Instant'and'Instant TP'or'Tween'end}createDropdown{parent=aS,title=
'Speed',pos=UDim2.fromOffset(8,182),size=UDim2.new(1,-16,0,28),multi=false,
stateKey='tweenSpeed',getItems=function()return P.SPEED end,getDisplayText=
function()return Q.tweenSpeed..' /s'end}aM.questPreviewLbl=mkLbl(aS,UDim2.
fromOffset(10,216),UDim2.new(1,-20,0,44),'Quest: (none detected)',Color3.
fromRGB(147,197,253),11,true)createToggleRow(aT,'Left-Click Attack',UDim2.
fromOffset(8,8),UDim2.new(1,-16,0,30),Q.autoClick,af.green,function(aU)Q.
autoClick=aU end)createToggleRow(aT,'Quest Priority Mode',UDim2.fromOffset(8,44)
,UDim2.new(1,-16,0,30),Q.questPriority,af.amber,function(aU)Q.questPriority=aU
end)createToggleRow(aT,'Auto World Travel',UDim2.fromOffset(8,80),UDim2.new(1,-
16,0,30),Q.autoWorldTravel,af.green,function(aU)Q.autoWorldTravel=aU end)
createToggleRow(aT,'Retreat on Stop',UDim2.fromOffset(8,116),UDim2.new(1,-16,0,
30),Q.autoRetreatOnStop,af.green,function(aU)Q.autoRetreatOnStop=aU end)
createToggleRow(aT,'Pior Spirit User',UDim2.fromOffset(8,152),UDim2.new(1,-16,0,
30),Q.prioritizeOverworldBoss,af.amber,function(aU)Q.prioritizeOverworldBoss=aU
end)createToggleRow(aT,'Prior Highest-Gem Camps',UDim2.fromOffset(8,188),UDim2.
new(1,-16,0,30),Q.prioritizeGemCamps,af.green,function(aU)Q.prioritizeGemCamps=
aU end)createToggleRow(aT,'Server Hop (Spirit User)',UDim2.fromOffset(8,224),
UDim2.new(1,-16,0,30),Q.hopForMiniBoss,af.purple,function(aU)Q.hopForMiniBoss=aU
end)local aU,aV=createCard(aR,UDim2.fromOffset(0,0),UDim2.new(0.5,-4,1,0)),
createCard(aR,UDim2.new(0.5,4,0,0),UDim2.new(0.5,-4,1,0))createStateButton(aU,
'Auto Overworld Boss',UDim2.fromOffset(8,8),UDim2.new(1,-16,0,32),'autoBoss',
function(aW)if not aW then cancelActiveTween()retreatUnits()V.Text='  Idle'end
end)aM.bossWorldDropdown=createDropdown{parent=aU,title='Boss World',pos=UDim2.
fromOffset(8,46),size=UDim2.new(1,-16,0,28),multi=false,stateKey='bossWorld',
getItems=getWorldChoices,getDisplayText=function()return Q.bossWorld=='Current'
and('Current ('..resolveWorldName'Current'..')')or Q.bossWorld end}
createPrimaryButton(aU,'Run Boss Cycle Now',UDim2.fromOffset(8,80),UDim2.new(1,-
16,0,30),af.accent,function()task.spawn(runOverworldBossCycle,V)end)local aW=
mkLbl(aU,UDim2.fromOffset(8,118),UDim2.new(1,-16,0,32),'  Cooldown: Ready!',
Color3.fromRGB(115,225,145),11,false,Enum.Font.GothamBold)aW.
BackgroundTransparency,aW.BackgroundColor3=0.36,af.control addCorner(aW,7)
addStroke(aW,af.border,0.9)aM.bossCooldownLabel=aW createToggleRow(aV,
'Auto Repair Gate',UDim2.fromOffset(8,8),UDim2.new(1,-16,0,30),Q.autoRepairGate,
af.green,function(aX)Q.autoRepairGate=aX end)createToggleRow(aV,
'Auto Challenge Boss',UDim2.fromOffset(8,44),UDim2.new(1,-16,0,30),Q.
autoChallengeBoss,af.green,function(aX)Q.autoChallengeBoss=aX end)
createToggleRow(aV,'Auto Open Boss Chest',UDim2.fromOffset(8,80),UDim2.new(1,-16
,0,30),Q.autoOpenChest,af.green,function(aX)Q.autoOpenChest=aX end)
createToggleRow(aV,'Auto Open Chests (Anti-Robux)',UDim2.fromOffset(8,118),UDim2
.new(1,-16,0,30),Q.autoOpenChests,af.green,function(aX)Q.autoOpenChests=aX end)
createToggleRow(aV,'Optional Key Chests (Safe)',UDim2.fromOffset(8,154),UDim2.
new(1,-16,0,30),Q.openKeyChests,af.amber,function(aX)Q.openKeyChests=aX end)
createPrimaryButton(aV,'Open Eligible Chests Now',UDim2.fromOffset(8,192),UDim2.
new(1,-16,0,30),af.accent,function()task.spawn(function()local aX=
openEligibleChests(resolveWorldName(Q.farmWorld),Q.openKeyChests,V)if aX==0 then
V.Text='  Chests: None ready (Robux guarded)'end end)end)createToggleRow(aT,
'Auto Defense (Solo)',UDim2.fromOffset(8,260),UDim2.new(1,-16,0,30),Q.
autoDefense,af.purple,function(aX)Q.autoDefense=aX Q.lastDefenseQueue=0 end)end
do local aN,aO=createCard(aJ.Quests,UDim2.fromOffset(0,0),UDim2.new(0.5,-4,1,0),
true),createCard(aJ.Quests,UDim2.new(0.5,4,0,0),UDim2.new(0.5,-4,1,0),true)
createStateButton(aN,'Full Auto Quest',UDim2.fromOffset(8,8),UDim2.new(1,-16,0,
32),'fullAutoQuest',function(aP)if not aP then cancelActiveTween()Q.
currentTarget=nil Q.clickedTarget=nil retreatUnits()V.Text='  Idle'end end)aM.
questMapDropdown=createDropdown{parent=aN,title='Quest Map',pos=UDim2.
fromOffset(8,46),size=UDim2.new(1,-16,0,28),multi=false,stateKey='questMap',
getItems=getWorldChoices,getDisplayText=function()return Q.questMap=='Current'
and('Current ('..resolveWorldName'Current'..')')or Q.questMap end}aM.
questlineDropdown=createDropdown{parent=aN,title='Questlines',pos=UDim2.
fromOffset(8,80),size=UDim2.new(1,-16,0,28),multi=true,setTable=Q.
selectedQuestlines,getItems=scanQuestlineChoices,getDisplayText=function()local
aP=0 for aQ in pairs(Q.selectedQuestlines)do aP=aP+1 end return aP==0 and
'All in Map'or(aP..' selected')end}createPrimaryButton(aN,
'Get / Turn-In Quests Now',UDim2.fromOffset(8,114),UDim2.new(1,-16,0,30),af.
accent,function()task.spawn(runAutoGetQuests,V)end)createToggleRow(aN,
'Auto Claim Finished Quests',UDim2.fromOffset(8,150),UDim2.new(1,-16,0,30),Q.
autoClaimFinishedQuests,af.green,function(aP)Q.autoClaimFinishedQuests=aP end)
local aP createDropdown{parent=aN,title='Quest Item',pos=UDim2.fromOffset(8,186)
,size=UDim2.new(1,-16,0,28),multi=false,getItems=scanQuestItemChoices,isSelected
=function(aQ)return aP and aP.value==aQ end,onToggle=function(aQ,aR)aP=aR end,
getDisplayText=function()return aP and aP.label or'Pick Quest Item'end}
createPrimaryButton(aN,'TP to Selected Quest Item',UDim2.fromOffset(8,220),UDim2
.new(1,-16,0,28),af.purple,function()task.spawn(function()local aQ=
scanQuestItemChoices()local aR=aP or aQ[1]if aR then executeTeleport({kind=
'inst',instance=aR.instance,worldId=aR.worldId,label=aR.label},V)else V.Text=
'  Quests: No Quest Items spawned'end end)end)createToggleRow(aO,
'Auto Get Quests (NPCs)',UDim2.fromOffset(8,8),UDim2.new(1,-16,0,30),Q.
autoGetQuests,af.green,function(aQ)Q.autoGetQuests=aQ end)createToggleRow(aO,
'Include Daily Quests',UDim2.fromOffset(8,44),UDim2.new(1,-16,0,30),Q.
includeDailyQuests,af.amber,function(aQ)Q.includeDailyQuests=aQ end)
createToggleRow(aO,'Include Weekly Quests',UDim2.fromOffset(8,80),UDim2.new(1,-
16,0,30),Q.includeWeeklyQuests,af.amber,function(aQ)Q.includeWeeklyQuests=aQ end
)createToggleRow(aO,'Include Stage Quests',UDim2.fromOffset(8,116),UDim2.new(1,-
16,0,30),Q.includeStageQuests,af.amber,function(aQ)Q.includeStageQuests=aQ end)
createToggleRow(aO,'Auto NPC Travel',UDim2.fromOffset(8,152),UDim2.new(1,-16,0,
30),Q.autoNpcTravel,af.green,function(aQ)Q.autoNpcTravel=aQ end)mkLbl(aO,UDim2.
fromOffset(10,190),UDim2.new(1,-20,0,90),
[[Checks QuestTracker first; if none accepted, travels to NPCs. Supports kill, collect, find, meet NPC, repair, boss & daily/weekly/stage quests.]]
,af.muted,11,true)end do local aN,aO=createCard(aJ.World,UDim2.fromOffset(0,0),
UDim2.new(0.5,-4,1,0)),createCard(aJ.World,UDim2.new(0.5,4,0,0),UDim2.new(0.5,-4
,1,0),true)local aP,aQ createDropdown{parent=aN,title='TP Group',pos=UDim2.
fromOffset(8,10),size=UDim2.new(1,-16,0,30),multi=false,getItems=function()
return P.TP_CATEGORY end,isSelected=function(aR)return Q.tpCategory==aR end,
onToggle=function(aR)Q.tpCategory=aR aP=nil if aQ then aQ.refresh()end end,
getDisplayText=function()return Q.tpCategory end}aQ=createDropdown{parent=aN,
title='Location',pos=UDim2.fromOffset(8,46),size=UDim2.new(1,-16,0,30),multi=
false,getItems=function()return getTeleportDestinations(Q.tpCategory)end,
isSelected=function(aR)return aP and aP.value==aR end,onToggle=function(aR,aS)aP
=aS end,getDisplayText=function()return aP and aP.label or'Select Location'end}
createPrimaryButton(aN,'Instant Teleport Now',UDim2.fromOffset(8,84),UDim2.new(1
,-16,0,32),af.accent,function()task.spawn(executeTeleport,aP,V)end)aM.
worldInfoLbl=mkLbl(aN,UDim2.fromOffset(10,126),UDim2.new(1,-20,0,90),
'World: -\nMode: -',Color3.fromRGB(147,197,253),11,true)createToggleRow(aO,
'Auto Buy Merchants',UDim2.fromOffset(8,8),UDim2.new(1,-16,0,28),Q.
autoBuyMerchants,af.green,function(aR)Q.autoBuyMerchants=aR end)aM.merchDrop=
createDropdown{parent=aO,title='Merchants',pos=UDim2.fromOffset(8,40),size=UDim2
.new(1,-16,0,28),multi=true,getItems=function()return P.MERCHANT_CURRENCY end,
isSelected=function(aR)return Q.selectedMerchants[aR]==true end,onToggle=
function(aR)Q.selectedMerchants[aR]=not(Q.selectedMerchants[aR]==true)Q.
pruneMerchantItemsForSelected()if aM.rebuildMerchantOffersUI then aM.
rebuildMerchantOffersUI()end if aM.merchBalanceLbl then aM.merchBalanceLbl.Text=
Q.getMerchantCostSummary()end end,onSelectAll=function(aR)for aS,aT in ipairs(aR
)do Q.selectedMerchants[aT.value]=true end Q.pruneMerchantItemsForSelected()if
aM.rebuildMerchantOffersUI then aM.rebuildMerchantOffersUI()end if aM.
merchBalanceLbl then aM.merchBalanceLbl.Text=Q.getMerchantCostSummary()end end,
onClear=function()for aR,aS in ipairs(P.MERCHANT_CURRENCY)do Q.selectedMerchants
[aS.value]=false end Q.pruneMerchantItemsForSelected()if aM.
rebuildMerchantOffersUI then aM.rebuildMerchantOffersUI()end if aM.
merchBalanceLbl then aM.merchBalanceLbl.Text=Q.getMerchantCostSummary()end end,
getDisplayText=function()local aR=0 for aS,aT in ipairs(P.MERCHANT_CURRENCY)do
if Q.selectedMerchants[aT.value]then aR=aR+1 end end return aR==0 and'None'or(aR
..' merchant(s)')end}local aR=Instance.new('ScrollingFrame',aO)aR.Position,aR.
Size,aR.BackgroundColor3,aR.BackgroundTransparency,aR.BorderSizePixel,aR.
ScrollBarThickness,aR.CanvasSize=UDim2.fromOffset(8,72),UDim2.new(1,-16,0,124),
af.bg,0.36,0,4,UDim2.fromOffset(0,0)addCorner(aR,7)addStroke(aR,af.border,0.9)aM
.rebuildMerchantOffersUI=function()for aS,aT in ipairs(aR:GetChildren())do if aT
:IsA'Frame'or aT:IsA'TextLabel'then aT:Destroy()end end local aS=
getMerchantItemChoices()if#aS==0 then mkLbl(aR,UDim2.fromOffset(8,8),UDim2.new(1
,-16,0,24),'Select a Merchant above to view & set Qty.',af.muted,11,false)aR.
CanvasSize=UDim2.fromOffset(0,36)return end if type(Q.merchantItemQtys)~='table'
then Q.merchantItemQtys={}end local aT=26 for aU,aV in ipairs(aS)do local aW=aV.
value local aX=Q.selectedMerchantItems[aW]==true local aY=Instance.new('Frame',
aR)aY.Position,aY.Size,aY.BackgroundColor3,aY.BackgroundTransparency,aY.
BorderSizePixel=UDim2.fromOffset(4,(aU-1)*(aT+3)+4),UDim2.new(1,-12,0,aT),af.
control,aX and 0.1 or 0.45,0 addCorner(aY,5)local aZ=createPrimaryButton(aY,aX
and'ON'or'OFF',UDim2.fromOffset(3,3),UDim2.fromOffset(30,20),aX and af.green or
af.card,function()Q.selectedMerchantItems[aW]=(not aX)or nil saveConfig()aM.
rebuildMerchantOffersUI()if aM.merchBalanceLbl then aM.merchBalanceLbl.Text=Q.
getMerchantCostSummary()end end)aZ.TextSize=9 local a_=mkLbl(aY,UDim2.
fromOffset(37,0),UDim2.new(1,-90,1,0),aV.label,aX and af.text or af.muted,10,
false,Enum.Font.GothamSemibold)a_.TextTruncate=Enum.TextTruncate.AtEnd local a0=
tonumber(aV.maxQty)or 99 local a1=math.clamp(math.floor(tonumber(Q.
merchantItemQtys[aW])or 0),0,a0)Q.merchantItemQtys[aW]=a1 local a2=Instance.new(
'TextBox',aY)a2.Position,a2.Size,a2.BackgroundColor3,a2.BackgroundTransparency,
a2.TextColor3=UDim2.new(1,-49,0,3),UDim2.fromOffset(45,20),af.bg,0.25,af.text a2
.PlaceholderText,a2.PlaceholderColor3,a2.Text,a2.Font,a2.TextSize='0=Max',af.
muted,tostring(a1),Enum.Font.Code,10 a2.ClearTextOnFocus=false addCorner(a2,4)
addStroke(a2,af.border,0.85)a2:GetPropertyChangedSignal'Text':Connect(function()
local W=a2.Text:gsub('%D','')if W~=''then local X=tonumber(W)if X and X>a0 then
W=tostring(a0)end end if a2.Text~=W then a2.Text=W end end)a2.FocusLost:Connect(
function()local W=math.clamp(math.floor(tonumber(a2.Text)or 0),0,a0)Q.
merchantItemQtys[aW]=W a2.Text=tostring(W)saveConfig()if aM.merchBalanceLbl then
aM.merchBalanceLbl.Text=Q.getMerchantCostSummary()end end)end aR.CanvasSize=
UDim2.fromOffset(0,#aS*(aT+3)+8)end aM.rebuildMerchantOffersUI()
createPrimaryButton(aO,'Buy Selected Offers Now',UDim2.fromOffset(8,200),UDim2.
new(1,-16,0,28),af.green,function()task.spawn(runAutoBuyMerchants,V,true)end)aM.
merchBalanceLbl=mkLbl(aO,UDim2.fromOffset(10,234),UDim2.new(1,-20,0,130),
'Gold: 0 | Medals: 0 | Tower: 0',af.muted,11,true)end do local aN,aO=createCard(
aJ.Rewards,UDim2.fromOffset(0,0),UDim2.new(0.5,-4,1,0)),createCard(aJ.Rewards,
UDim2.new(0.5,4,0,0),UDim2.new(0.5,-4,1,0))createToggleRow(aN,
'Auto Claim Rewards',UDim2.fromOffset(8,10),UDim2.new(1,-16,0,32),Q.
autoClaimRewards,af.green,function(aP)Q.autoClaimRewards=aP end)createDropdown{
parent=aN,title='Sources',pos=UDim2.fromOffset(8,48),size=UDim2.new(1,-16,0,30),
multi=true,setTable=Q.rewardSources,getItems=function()return P.REWARD_SOURCE
end,getDisplayText=function()local aP=0 for aQ,aR in pairs(Q.rewardSources)do if
aR then aP=aP+1 end end return aP..' enabled'end}createPrimaryButton(aN,
'Claim All Selected Now',UDim2.fromOffset(8,86),UDim2.new(1,-16,0,32),af.accent,
function()task.spawn(runAutoClaimRewards,V,true)end)createToggleRow(aN,
'Auto Collect Christmas Gifts (30m)',UDim2.fromOffset(8,124),UDim2.new(1,-16,0,
30),Q.autoChristmasGifts,af.amber,function(aP)Q.autoChristmasGifts=aP if aP then
Q.lastChristmasGiftCheck=0 end end)mkLbl(aN,UDim2.fromOffset(10,160),UDim2.new(1
,-20,0,96),
[[Daily Bonus, Holiday Calendar, Milestones, Season Pass, Countdown Pack, Free Store Claims, Discoveries & Christmas Gifts.]]
,af.muted,11,true)mkLbl(aO,UDim2.fromOffset(10,8),UDim2.new(1,-20,0,20),
'Code Redeemer (Single or Batch):',af.text,11,false,Enum.Font.GothamBold)local
aP=Instance.new('TextBox',aO)aP.Position,aP.Size,aP.BackgroundColor3,aP.
BackgroundTransparency,aP.TextColor3=UDim2.fromOffset(8,32),UDim2.new(1,-16,0,
130),af.bg,0.34,af.text aP.PlaceholderText,aP.PlaceholderColor3,aP.Text,aP.Font,
aP.TextSize='Enter 1 code or multiple (newline / comma)...',af.muted,'',Enum.
Font.Code,11 aP.MultiLine,aP.ClearTextOnFocus,aP.TextWrapped,aP.TextXAlignment,
aP.TextYAlignment=true,false,true,Enum.TextXAlignment.Left,Enum.TextYAlignment.
Top addCorner(aP,8)addStroke(aP,af.border,0.9)local aQ=mkLbl(aO,UDim2.
fromOffset(10,204),UDim2.new(1,-20,0,32),'Ready to redeem',Color3.fromRGB(147,
197,253),11,true)createPrimaryButton(aO,'Redeem Code(s)',UDim2.fromOffset(8,168)
,UDim2.new(0.65,-10,0,30),af.green,function()task.spawn(redeemCodesBatch,aP.Text
,V,aQ)end)createPrimaryButton(aO,'Clear',UDim2.new(0.65,2,0,168),UDim2.new(0.35,
-10,0,30),af.control,function()aP.Text=''aQ.Text='Cleared'end)
createPrimaryButton(aO,'Fill Desert Update Codes',UDim2.fromOffset(8,240),UDim2.
new(1,-16,0,30),af.accent,function()aP.Text='desertrace\ndesertshutdown'aQ.Text=
'Press Redeem to use them'end)end do local aN,aO=createCard(aJ.Summon,UDim2.
fromOffset(0,0),UDim2.new(0.5,-4,1,0)),createCard(aJ.Summon,UDim2.new(0.5,4,0,0)
,UDim2.new(0.5,-4,1,0))aM.summonStartBtn=createStateButton(aN,'Fast Auto Summon'
,UDim2.fromOffset(8,8),UDim2.new(1,-16,0,32),'autoSummon')aM.bannerDropdown=
createDropdown{parent=aN,title='Banner',pos=UDim2.fromOffset(8,46),size=UDim2.
new(1,-16,0,28),multi=false,stateKey='summonBanner',getItems=getBannerChoices,
getDisplayText=function()local aP=E and E[Q.summonBanner]return(aP and aP.
displayName)or Q.summonBanner end}createDropdown{parent=aN,title='Pull Count',
pos=UDim2.fromOffset(8,80),size=UDim2.new(1,-16,0,28),multi=false,stateKey=
'summonCount',getItems=function()return P.PULL_COUNT end,getDisplayText=function
()return Q.summonCount..'x'end}createDropdown{parent=aN,title='Booster',pos=
UDim2.fromOffset(8,114),size=UDim2.new(1,-16,0,28),multi=false,stateKey=
'summonBooster',getItems=function()return P.BOOSTER end,getDisplayText=function(
)for aP,aQ in ipairs(P.BOOSTER)do if aQ.value==Q.summonBooster then return aQ.
label end end return'None'end}createDropdown{parent=aN,title='Delay',pos=UDim2.
fromOffset(8,148),size=UDim2.new(1,-16,0,28),multi=false,stateKey='summonDelay',
getItems=function()return P.PULL_DELAY end,getDisplayText=function()return math.
floor(Q.summonDelay*1000)..' ms'end}aM.stopTargetDropdown=createDropdown{parent=
aN,title='Stop At',pos=UDim2.fromOffset(8,182),size=UDim2.new(1,-16,0,28),multi=
true,setTable=Q.stopSummonTargets,getItems=getBannerPoolChoices,getDisplayText=
function()local aP=0 for aQ in pairs(Q.stopSummonTargets)do aP=aP+1 end return
aP==0 and'Never Stop'or(aP..' target(s)')end}aM.summonGemsLbl=mkLbl(aN,UDim2.
fromOffset(10,218),UDim2.new(1,-20,0,24),'Gems: 0 | Units: 0',Color3.fromRGB(147
,197,253),11,false,Enum.Font.GothamSemibold)createToggleRow(aO,
'Skip Summon Animation',UDim2.fromOffset(8,10),UDim2.new(1,-16,0,32),Q.
skipAnimation,af.green,function(aP)Q.skipAnimation=aP end)createToggleRow(aO,
'Auto-Lock Mythic/Secret/Shiny',UDim2.fromOffset(8,48),UDim2.new(1,-16,0,32),Q.
autoLockHigh,af.green,function(aP)Q.autoLockHigh=aP end)createToggleRow(aO,
'Auto-Dismantle Rarities',UDim2.fromOffset(8,86),UDim2.new(1,-16,0,32),Q.
autoDismantle,af.amber,function(aP)Q.autoDismantle=aP end)createDropdown{parent=
aO,title='Dismantle',pos=UDim2.fromOffset(8,126),size=UDim2.new(1,-16,0,28),
multi=true,setTable=Q.dismantleRarities,getItems=getRarityChoices,getDisplayText
=function()local aP={}for aQ in pairs(Q.dismantleRarities)do table.insert(aP,aQ)
end table.sort(aP)return#aP==0 and'None'or table.concat(aP,', ')end}
createPrimaryButton(aO,'Pull Once Now',UDim2.fromOffset(8,164),UDim2.new(1,-16,0
,30),af.accent,function()task.spawn(runOneSummon,V)end)end do local aN=
createCard(aJ.Units,UDim2.fromOffset(0,0),UDim2.new(0.5,-4,1,0),true)local aO=
createCard(aJ.Units,UDim2.new(0.5,4,0,0),UDim2.new(0.5,-4,1,0),true)local 
function champLabelByUid(aP)if not aP then return'Select Champion...'end local
aQ=getDataSnapshot()local aR=aQ and aQ.Champions and aQ.Champions[aP]if not aR
then return tostring(aP)end local aS=getChampionInfo(aR.id)local aT=(G and G.
resolve)and G.resolve(aR).level or 1 return string.format('%s Lv.%d',aS,aT)end
aM.unitDrop=createDropdown{parent=aN,title='Unit',pos=UDim2.fromOffset(8,8),size
=UDim2.new(1,-16,0,28),multi=false,stateKey='unitSelectedUid',getItems=
getChampionChoices,getDisplayText=function()return champLabelByUid(Q.
unitSelectedUid)end}createDropdown{parent=aN,title='Min Grade',pos=UDim2.
fromOffset(8,40),size=UDim2.new(1,-16,0,28),multi=false,stateKey=
'statTargetGrade',getItems=function()return P.STAT_GRADE end,getDisplayText=
function()return tostring(Q.statTargetGrade or'S')..'+'end}createDropdown{parent
=aN,title='Lock Stats',pos=UDim2.fromOffset(8,72),size=UDim2.new(1,-16,0,28),
multi=true,setTable=Q.statLocks,getItems=function()return P.STAT_NAMES end,
getDisplayText=function()local aP={}for aQ,aR in pairs(Q.statLocks)do if aR then
table.insert(aP,aQ)end end table.sort(aP)return#aP==0 and'None'or table.concat(
aP,', ')end}aM.statRollBtn=createStateButton(aN,'Auto Reroll Stats',UDim2.
fromOffset(8,106),UDim2.new(1,-16,0,32),'autoStatReroll')createPrimaryButton(aN,
'Roll Stats Once',UDim2.fromOffset(8,142),UDim2.new(1,-16,0,28),af.accent,
function()task.spawn(runStatRerollStep,V)end)aM.unitStatInfoLbl=mkLbl(aN,UDim2.
fromOffset(10,176),UDim2.new(1,-20,0,84),
'Stat Rerolls: 0 | Locks: 0\nUnit: None selected',Color3.fromRGB(147,197,253),11
,true,Enum.Font.GothamSemibold)aM.traitUnitDrop=createDropdown{parent=aO,title=
'Trait Unit',pos=UDim2.fromOffset(8,8),size=UDim2.new(1,-16,0,28),multi=false,
stateKey='traitUnitUid',getItems=getChampionChoices,getDisplayText=function()
return champLabelByUid(Q.traitUnitUid)end}createDropdown{parent=aO,title=
'Trait Pool',pos=UDim2.fromOffset(8,40),size=UDim2.new(1,-16,0,28),multi=false,
stateKey='traitPool',getItems=function()return P.TRAIT_POOL end,getDisplayText=
function()return Q.traitPool=='holiday'and'Holiday'or'Normal'end}createDropdown{
parent=aO,title='Trait Slot',pos=UDim2.fromOffset(8,72),size=UDim2.new(1,-16,0,
28),multi=false,stateKey='traitSlot',getItems=function()return P.TRAIT_SLOT end,
getDisplayText=function()for aP,aQ in ipairs(P.TRAIT_SLOT)do if aQ.value==Q.
traitSlot then return aQ.label end end return tostring(Q.traitSlot)end}
createDropdown{parent=aO,title='Target Traits',pos=UDim2.fromOffset(8,104),size=
UDim2.new(1,-16,0,28),multi=true,setTable=Q.targetTraits,getItems=
getTraitChoices,getDisplayText=function()local aP=0 for aQ,aR in pairs(Q.
targetTraits)do if aR then aP=aP+1 end end return aP==0 and'Select Traits...'or(
aP..' target(s)')end}createToggleRow(aO,'Safety Guard (Keep Mythic/Secret)',
UDim2.fromOffset(8,136),UDim2.new(1,-16,0,28),Q.traitSafetyGuard,af.amber,
function(aP)Q.traitSafetyGuard=aP end)aM.traitRollBtn=createStateButton(aO,
'Auto Roll Trait',UDim2.fromOffset(8,168),UDim2.new(1,-16,0,32),
'autoTraitReroll')createPrimaryButton(aO,'Roll Trait Once',UDim2.fromOffset(8,
204),UDim2.new(1,-16,0,28),af.accent,function()task.spawn(runTraitRerollStep,V)
end)aM.unitTraitInfoLbl=mkLbl(aO,UDim2.fromOffset(10,238),UDim2.new(1,-20,0,84),
'Tokens: 0 | Holiday: 0\nTrait Unit: None',Color3.fromRGB(147,197,253),11,true,
Enum.Font.GothamSemibold)end do local aN=Instance.new('Frame',aJ.Raids)aN.Size,
aN.BackgroundTransparency=UDim2.new(1,0,0,28),1 local aO,aP={},{}local aQ=
makeSubTabBtn(aN,aJ.Raids,aP,aO,'Raid','Raid',1,5,Q.raidsSubTab,function(aQ)Q.
raidsSubTab=aQ end)local aR=makeSubTabBtn(aN,aJ.Raids,aP,aO,'Boons','Boons',2,5,
Q.raidsSubTab,function(aR)Q.raidsSubTab=aR end)local aS=makeSubTabBtn(aN,aJ.
Raids,aP,aO,'Tower','Tower',3,5,Q.raidsSubTab,function(aS)Q.raidsSubTab=aS end)
local aT=makeSubTabBtn(aN,aJ.Raids,aP,aO,'Stage','Raid(Quest)',4,5,Q.raidsSubTab
,function(aT)Q.raidsSubTab=aT end)local aU=makeSubTabBtn(aN,aJ.Raids,aP,aO,
'Server','Server',5,5,Q.raidsSubTab,function(aU)Q.raidsSubTab=aU end)local aV,aW
=createCard(aQ,UDim2.fromOffset(0,0),UDim2.new(0.5,-4,1,0),true),createCard(aQ,
UDim2.new(0.5,4,0,0),UDim2.new(0.5,-4,1,0),true)createStateButton(aV,'Auto Raid'
,UDim2.fromOffset(8,8),UDim2.new(1,-16,0,32),'autoRaid')createDropdown{parent=aV
,title='Raid',pos=UDim2.fromOffset(8,44),size=UDim2.new(1,-16,0,28),multi=false,
stateKey='raidBaseId',getItems=getRaidChoices,getDisplayText=function()local aX=
Q.raidBaseId if not aX or aX==''or aX=='offered'then return
'Offered (Use Priority)'end local aY=K and K.getBase and K.getBase(aX)if aY and
aY.displayName then return aY.displayName end for aZ,a_ in ipairs(P.
FALLBACK_RAIDS)do if a_.value==aX then return a_.label end end return aX end}
createDropdown{parent=aV,title='Tier',pos=UDim2.fromOffset(8,76),size=UDim2.new(
1,-16,0,28),multi=false,stateKey='raidTier',getItems=getRaidTierChoices,
getDisplayText=function()return Q.raidTier==0 and'Intro (0)'or('Tier '..Q.
raidTier)end}createToggleRow(aV,'Farm Other on Raid Wait',UDim2.fromOffset(8,108
),UDim2.new(1,-16,0,28),Q.raidWaitFallbackFarm,af.amber,function(aX)Q.
raidWaitFallbackFarm=aX end)aM.raidCooldownLbl=mkLbl(aV,UDim2.fromOffset(10,138)
,UDim2.new(1,-20,0,20),'Raid Status: Ready',af.muted,11,false,Enum.Font.
GothamSemibold)mkLbl(aV,UDim2.fromOffset(10,160),UDim2.new(1,-20,0,16),
'Map Priority (Toggle & Drag):',af.muted,10,false,Enum.Font.GothamSemibold)local
aX=Instance.new('ScrollingFrame',aV)aX.Position,aX.Size,aX.BackgroundColor3,aX.
BackgroundTransparency,aX.BorderSizePixel,aX.ScrollBarThickness,aX.CanvasSize=
UDim2.fromOffset(8,178),UDim2.new(1,-16,0,122),af.bg,0.36,0,4,UDim2.fromOffset(0
,0)addCorner(aX,7)addStroke(aX,af.border,0.9)aM.rebuildRaidMapListUI=function()Q
.syncRaidMapSettings()for aY,aZ in ipairs(aX:GetChildren())do if aZ:IsA'Frame'
then aZ:Destroy()end end local aY,aZ=Q.raidPriority,24 for a_,a0 in ipairs(aY)do
local a1=K and K.getBase and K.getBase(a0)local a2=Q.raidSelectedMaps[a0]~=false
local W=Instance.new('Frame',aX)W.Position,W.Size,W.BackgroundColor3,W.
BackgroundTransparency,W.BorderSizePixel=UDim2.fromOffset(4,(a_-1)*(aZ+3)+4),
UDim2.new(1,-12,0,aZ),af.control,a2 and 0.1 or 0.45,0 addCorner(W,5)local X=
createPrimaryButton(W,a2 and'ON'or'OFF',UDim2.fromOffset(3,2),UDim2.fromOffset(
32,20),a2 and af.green or af.card,function()Q.raidSelectedMaps[a0]=not a2 if Q.
autoExecuteOnTeleport then saveConfig()end aM.rebuildRaidMapListUI()end)X.
TextSize=9 local Y=Instance.new('TextButton',W)Y.Position,Y.Size,Y.
BackgroundTransparency,Y.Text,Y.TextColor3,Y.Font,Y.TextSize,Y.TextXAlignment,Y.
TextTruncate=UDim2.fromOffset(38,0),UDim2.new(1,-42,1,0),1,string.format(
'::  #%d %s',a_,(a1 and a1.displayName)or a0),a2 and af.text or af.muted,Enum.
Font.GothamSemibold,11,Enum.TextXAlignment.Left,Enum.TextTruncate.AtEnd Y.
InputBegan:Connect(function(_)if _.UserInputType~=Enum.UserInputType.
MouseButton1 and _.UserInputType~=Enum.UserInputType.Touch then return end local
a3,a4,a5=a_,a_,false W.BackgroundColor3=af.accent W.BackgroundTransparency=0.05
W.ZIndex=20 aX.ScrollingEnabled=false local a6,a7,a8 local function finishDrag()
if a5 then return end a5=true if a6 then a6:Disconnect()end if a7 then a7:
Disconnect()end if a8 then a8:Disconnect()end aX.ScrollingEnabled=true if a4~=a3
then local a9=Q.raidPriority local ba=table.remove(a9,a3)if ba then table.
insert(a9,math.clamp(a4,1,#a9+1),ba)end if Q.autoExecuteOnTeleport then
saveConfig()end end aM.rebuildRaidMapListUI()end a6=d.InputChanged:Connect(
function(a9)if a9.UserInputType==Enum.UserInputType.MouseMovement or a9.
UserInputType==Enum.UserInputType.Touch then local ba=((a9.Position.Y-aX.
AbsolutePosition.Y)/math.max(ay.Scale,0.5))+aX.CanvasPosition.Y local bb=math.
clamp(math.floor((ba-4)/(aZ+3))+1,1,#Q.raidPriority)if bb~=a4 then a4=bb W.
Position=UDim2.fromOffset(4,(a4-1)*(aZ+3)+4)end end end)a7=d.InputEnded:Connect(
function(a9)if a9.UserInputType==Enum.UserInputType.MouseButton1 or a9.
UserInputType==Enum.UserInputType.Touch then finishDrag()end end)a8=_:
GetPropertyChangedSignal'UserInputState':Connect(function()if _.UserInputState==
Enum.UserInputState.End or _.UserInputState==Enum.UserInputState.Cancel then
finishDrag()end end)end)end aX.CanvasSize=UDim2.fromOffset(0,#aY*(aZ+3)+8)end aM
.rebuildRaidMapListUI()createToggleRow(aW,'Auto-Start Raid Lobby',UDim2.
fromOffset(8,8),UDim2.new(1,-16,0,30),Q.raidAutoStart,af.green,function(aY)Q.
raidAutoStart=aY end)createToggleRow(aW,'Auto-Engage Waves & TP',UDim2.
fromOffset(8,44),UDim2.new(1,-16,0,30),Q.raidAutoEngage,af.green,function(aY)Q.
raidAutoEngage=aY end)createToggleRow(aW,'Auto-Vote Boons (Priority)',UDim2.
fromOffset(8,80),UDim2.new(1,-16,0,30),Q.autoVoteBoons,af.green,function(aY)Q.
autoVoteBoons=aY end)createToggleRow(aW,'Auto-Ready Next Stage',UDim2.
fromOffset(8,116),UDim2.new(1,-16,0,30),Q.autoReadyNextStage,af.green,function(
aY)Q.autoReadyNextStage=aY end)createToggleRow(aW,'Auto Open Raid Chests',UDim2.
fromOffset(8,152),UDim2.new(1,-16,0,30),Q.autoOpenChests,af.green,function(aY)Q.
autoOpenChests=aY Q.autoOpenChest=aY end)createToggleRow(aW,
'Open Big / Key Chests',UDim2.fromOffset(8,188),UDim2.new(1,-16,0,30),Q.
openKeyChests,af.amber,function(aY)Q.openKeyChests=aY end)createToggleRow(aW,
'Safe Weeping Bud (Kite)',UDim2.fromOffset(8,224),UDim2.new(1,-16,0,30),Q.
raidSafeWeepingBud,af.amber,function(aY)Q.raidSafeWeepingBud=aY end)
createToggleRow(aW,'Swap Loot Team for Chests',UDim2.fromOffset(8,260),UDim2.
new(1,-16,0,30),Q.raidChestSwapTeam,af.amber,function(aY)Q.raidChestSwapTeam=aY
end)createDropdown{parent=aW,title='Loot Team',pos=UDim2.fromOffset(8,296),size=
UDim2.new(1,-16,0,28),multi=false,stateKey='raidLootTeamSlot',getItems=Q.
getTeamSlotChoices,getDisplayText=function()return'Team '..tostring(Q.
raidLootTeamSlot or 2)end}local aY=createCard(aR,UDim2.fromOffset(0,0),UDim2.
new(1,0,1,0))mkLbl(aY,UDim2.fromOffset(10,6),UDim2.new(0.65,0,0,22),
'Drag rows (or ^/v) to rank Boon Priority (#1 = Top)',af.muted,11,false,Enum.
Font.GothamSemibold)local aZ=Instance.new('ScrollingFrame',aY)aZ.Position,aZ.
Size,aZ.BackgroundColor3,aZ.BackgroundTransparency,aZ.BorderSizePixel,aZ.
ScrollBarThickness,aZ.CanvasSize=UDim2.fromOffset(8,32),UDim2.new(1,-16,1,-40),
af.bg,0.36,0,4,UDim2.fromOffset(0,0)addCorner(aZ,8)addStroke(aZ,af.border,0.9)
local a_=26 aM.rebuildBoonListUI=function()for a0,a1 in ipairs(aZ:GetChildren())
do if a1:IsA'Frame'then a1:Destroy()end end local a0=Q.boonPriority for a1,a2 in
ipairs(a0)do local a3=K and K.getBoon and K.getBoon(a2)local a4=Instance.new(
'Frame',aZ)a4.Position,a4.Size,a4.BackgroundColor3,a4.BorderSizePixel=UDim2.
fromOffset(4,(a1-1)*(a_+3)+4),UDim2.new(1,-12,0,a_),af.control,0 addCorner(a4,5)
local a5=Instance.new('TextButton',a4)a5.Size,a5.BackgroundTransparency,a5.Text,
a5.TextColor3,a5.Font,a5.TextSize,a5.TextXAlignment,a5.TextTruncate=UDim2.new(1,
-56,1,0),1,string.format('  ::  #%d  %s (%s)',a1,(a3 and a3.name)or a2,a2),af.
text,Enum.Font.GothamSemibold,11,Enum.TextXAlignment.Left,Enum.TextTruncate.
AtEnd a5.InputBegan:Connect(function(a6)if a6.UserInputType~=Enum.UserInputType.
MouseButton1 and a6.UserInputType~=Enum.UserInputType.Touch then return end
local a7,a8=a1,a1 a4.BackgroundColor3=af.accent a4.ZIndex=20 local a9,ba a9=d.
InputChanged:Connect(function(bb)if bb.UserInputType==Enum.UserInputType.
MouseMovement or bb.UserInputType==Enum.UserInputType.Touch then local W=math.
clamp(math.floor(((bb.Position.Y-aZ.AbsolutePosition.Y)+aZ.CanvasPosition.Y)/(a_
+3))+1,1,#a0)if W~=a8 then a8=W a4.Position=UDim2.fromOffset(4,(a8-1)*(a_+3)+4)
end end end)ba=d.InputEnded:Connect(function(bb)if bb.UserInputType==Enum.
UserInputType.MouseButton1 or bb.UserInputType==Enum.UserInputType.Touch then a9
:Disconnect()ba:Disconnect()if a8~=a7 then local W=table.remove(a0,a7)table.
insert(a0,a8,W)if Q.autoExecuteOnTeleport then saveConfig()end end aM.
rebuildBoonListUI()end end)end)createPrimaryButton(a4,'^',UDim2.new(1,-52,0,3),
UDim2.fromOffset(22,20),af.card,function()if a1>1 then a0[a1],a0[a1-1]=a0[a1-1],
a0[a1]if Q.autoExecuteOnTeleport then saveConfig()end aM.rebuildBoonListUI()end
end).TextSize=10 createPrimaryButton(a4,'v',UDim2.new(1,-26,0,3),UDim2.
fromOffset(22,20),af.card,function()if a1<#a0 then a0[a1],a0[a1+1]=a0[a1+1],a0[
a1]if Q.autoExecuteOnTeleport then saveConfig()end aM.rebuildBoonListUI()end end
).TextSize=10 end aZ.CanvasSize=UDim2.fromOffset(0,#a0*(a_+3)+10)end
createPrimaryButton(aY,'Reset Default Order',UDim2.new(1,-138,0,4),UDim2.
fromOffset(130,24),af.control,function()Q.boonPriority=getDefaultBoonPriority()
if Q.autoExecuteOnTeleport then saveConfig()end aM.rebuildBoonListUI()end)do
local a0,a1=createCard(aS,UDim2.fromOffset(0,0),UDim2.new(0.5,-4,1,0)),
createCard(aS,UDim2.new(0.5,4,0,0),UDim2.new(0.5,-4,1,0))createStateButton(a0,
'Auto Tower',UDim2.fromOffset(8,8),UDim2.new(1,-16,0,32),'autoTower')
createDropdown{parent=a0,title='Tower',pos=UDim2.fromOffset(8,46),size=UDim2.
new(1,-16,0,28),multi=false,stateKey='towerId',getItems=function()return P.
TOWER_TYPE end,getDisplayText=function()return Q.towerId=='elemental'and
'Elemental Tower'or'Infinite Tower'end}createToggleRow(a1,'Auto-Start Tower',
UDim2.fromOffset(8,8),UDim2.new(1,-16,0,30),Q.towerAutoStart,af.green,function(
a2)Q.towerAutoStart=a2 end)createToggleRow(a1,'Auto-Engage Waves & TP',UDim2.
fromOffset(8,44),UDim2.new(1,-16,0,30),Q.towerAutoEngage,af.green,function(a2)Q.
towerAutoEngage=a2 end)createToggleRow(a1,'Auto-Claim On Result',UDim2.
fromOffset(8,80),UDim2.new(1,-16,0,30),Q.towerAutoClaim,af.green,function(a2)Q.
towerAutoClaim=a2 end)end do local a0,a1=createCard(aT,UDim2.fromOffset(0,0),
UDim2.new(0.5,-4,1,0)),createCard(aT,UDim2.new(0.5,4,0,0),UDim2.new(0.5,-4,1,0))
createStateButton(a0,'Raid(Quest)',UDim2.fromOffset(8,8),UDim2.new(1,-16,0,32),
'autoStage')createDropdown{parent=a0,title='Mission',pos=UDim2.fromOffset(8,46),
size=UDim2.new(1,-16,0,28),multi=false,stateKey='stageMissionId',getItems=
getStageMissionChoices,getDisplayText=function()local a2,a3=pcall(function()
return L and L.get(Q.stageMissionId)end)if a2 and a3 and(a3.name or a3.title)
then return a3.name or a3.title end for a4,a5 in ipairs(P.FALLBACK_MISSIONS)do
if a5.value==Q.stageMissionId then return a5.label:gsub(' %[.-%]$','')end end
return tostring(Q.stageMissionId)end}createDropdown{parent=a0,title='End Vote',
pos=UDim2.fromOffset(8,80),size=UDim2.new(1,-16,0,28),multi=false,stateKey=
'afterMatchVote',getItems=function()return P.AFTER_MATCH_VOTE end,getDisplayText
=function()return Q.afterMatchVote end}createToggleRow(a1,
'Auto-Start Raid(Quest) Lobby',UDim2.fromOffset(8,8),UDim2.new(1,-16,0,30),Q.
stageAutoStart,af.green,function(a2)Q.stageAutoStart=a2 end)createToggleRow(a1,
'Auto-Engage Waves & TP',UDim2.fromOffset(8,44),UDim2.new(1,-16,0,30),Q.
stageAutoEngage,af.green,function(a2)Q.stageAutoEngage=a2 end)createToggleRow(a1
,'Auto-Skip Cutscenes',UDim2.fromOffset(8,80),UDim2.new(1,-16,0,30),Q.
autoSkipCutscenes,af.green,function(a2)Q.autoSkipCutscenes=a2 end)end do local
a0,a1=createCard(aU,UDim2.fromOffset(0,0),UDim2.new(0.5,-4,1,0)),createCard(aU,
UDim2.new(0.5,4,0,0),UDim2.new(0.5,-4,1,0))createDropdown{parent=a0,title=
'Return To',pos=UDim2.fromOffset(8,10),size=UDim2.new(1,-16,0,30),multi=false,
stateKey='returnServerMode',getItems=function()return P.RETURN_SERVER_MODE end,
getDisplayText=function()for a2,a3 in ipairs(P.RETURN_SERVER_MODE)do if a3.value
==Q.returnServerMode then return a3.label end end return'Lobby (Normal)'end}
createToggleRow(a0,'Join On Raid Cooldown',UDim2.fromOffset(8,46),UDim2.new(1,-
16,0,30),Q.autoReturnPostRun,af.green,function(a2)Q.autoReturnPostRun=a2 end)
createPrimaryButton(a0,'Save Current Server as Private',UDim2.fromOffset(8,84),
UDim2.new(1,-16,0,30),af.accent,function()local a2=(type(identifyexecutor)==
'function'and tostring(identifyexecutor()):lower():find'xeno'~=nil)Q.
savedServerPlaceId=game.PlaceId Q.savedServerJobId=game.JobId Q.
savedServerIsPrivate=(not a2)and(game.PrivateServerId~=''or game.
PrivateServerOwnerId~=0)or false Q.customReturnFailed=false Q.
customReturnPending=false saveConfig()V.Text='  Saved current server!'end)
createPrimaryButton(a0,'Return to Picked Server Now',UDim2.fromOffset(8,120),
UDim2.new(1,-16,0,30),af.green,function()Q.customReturnFailed=false Q.
customReturnPending=false Q.lastReturnAttempt=0 if not returnToCustomServer(V)
then V.Text='  No custom server saved'end end)createPrimaryButton(a0,
'Join Emptiest Server Now',UDim2.fromOffset(8,156),UDim2.new(1,-16,0,30),af.
purple,function()task.spawn(function()local a2=workspace:GetAttribute
'GamemodeId'or'overworld'local a3=(a2=='overworld')and game.PlaceId or(Q.
preRunPlaceId>0 and Q.preRunPlaceId or Q.savedServerPlaceId)if not
teleportToEmptiestServer(a3,V,false)then V.Text=
'  No emptier public server found'end end)end)aM.serverInfoLbl=mkLbl(a1,UDim2.
fromOffset(10,10),UDim2.new(1,-20,1,-20),
'Current Job: -\nPre-Run Job: -\nSaved Private: -',Color3.fromRGB(147,197,253),
11,true,Enum.Font.Code)end end do local aN=Instance.new('Frame',aJ.Config)aN.
Size,aN.BackgroundTransparency=UDim2.new(1,0,0,28),1 local aO,aP={},{}if Q.
configSubTab~='General'and Q.configSubTab~='SkillCast'and Q.configSubTab~=
'AfkBot'and Q.configSubTab~='Webhook'then Q.configSubTab='General'end local aQ=
makeSubTabBtn(aN,aJ.Config,aP,aO,'General','General',1,4,Q.configSubTab,function
(aQ)Q.configSubTab=aQ end)local aR=makeSubTabBtn(aN,aJ.Config,aP,aO,'SkillCast',
'SKILL CAST',2,4,Q.configSubTab,function(aR)Q.configSubTab=aR end)local aS=
makeSubTabBtn(aN,aJ.Config,aP,aO,'AfkBot','AFK BOT',3,4,Q.configSubTab,function(
aS)Q.configSubTab=aS end)local aT=makeSubTabBtn(aN,aJ.Config,aP,aO,'Webhook',
'Webhook',4,4,Q.configSubTab,function(aT)Q.configSubTab=aT end)local aU,aV=
createCard(aR,UDim2.fromOffset(0,0),UDim2.new(0.5,-4,1,0)),createCard(aR,UDim2.
new(0.5,4,0,0),UDim2.new(0.5,-4,1,0))createToggleRow(aU,'Auto Abilities',UDim2.
fromOffset(8,10),UDim2.new(1,-16,0,32),Q.autoAbilities,af.green,function(aW)Q.
autoAbilities=aW end)aM.abilitySlotDropdown=createDropdown{parent=aU,title=
'Ability Slots',pos=UDim2.fromOffset(8,48),size=UDim2.new(1,-16,0,28),multi=true
,getItems=getAbilitySlotChoices,isSelected=function(aW)return Q.abilitySlots[aW]
==true end,onToggle=function(aW)Q.abilitySlots[aW]=not(Q.abilitySlots[aW]==true)
end,onSelectAll=function()for aW=1,10 do Q.abilitySlots[aW]=true end end,onClear
=function()for aW=1,10 do Q.abilitySlots[aW]=false end end,getDisplayText=
function()local aW={}for aX=1,10 do if Q.abilitySlots[aX]then table.insert(aW,
tostring(aX))end end return#aW==0 and'None'or(#aW==10 and'All (1-10)'or table.
concat(aW,','))end}createDropdown{parent=aU,title='Cast Delay',pos=UDim2.
fromOffset(8,82),size=UDim2.new(1,-16,0,28),multi=false,stateKey=
'abilityInterval',getItems=function()return P.ABILITY_INTERVAL end,
getDisplayText=function()return string.format('%.2fs',Q.abilityInterval)end}
createToggleRow(aU,'Minimal Cast (Save Skills)',UDim2.fromOffset(8,116),UDim2.
new(1,-16,0,30),Q.smartBudgetCast,af.purple,function(aW)Q.smartBudgetCast=aW end
)createDropdown{parent=aU,title='Basic Finish',pos=UDim2.fromOffset(8,152),size=
UDim2.new(1,-16,0,28),multi=false,stateKey='smartBudgetBasicHits',getItems=
function()return{{label='0 Hits (Pure Skill)',value=0},{label='1 Hit',value=1},{
label='2 Hits (Recommended)',value=2},{label='3 Hits',value=3},{label='4 Hits',
value=4}}end,getDisplayText=function()return tostring(Q.smartBudgetBasicHits or
2)..' Hits'end}mkLbl(aU,UDim2.fromOffset(10,186),UDim2.new(1,-20,1,-192),
[[Minimal Cast reads mob pack HP & each hero's exact skill/basic damage to cast the fewest skills needed.]]
,Color3.fromRGB(147,197,253),11,true)createToggleRow(aV,
'Smart Cast (Shield Mode)',UDim2.fromOffset(8,10),UDim2.new(1,-16,0,32),Q.
smartCastEnabled,af.amber,function(aW)Q.smartCastEnabled=aW end)aM.
shieldBreakDropdown=createDropdown{parent=aV,title='Break Shield',pos=UDim2.
fromOffset(8,48),size=UDim2.new(1,-16,0,28),multi=true,getItems=
getAbilitySlotChoices,isSelected=function(aW)return Q.shieldBreakSlots[aW]==true
end,onToggle=function(aW)Q.shieldBreakSlots[aW]=not(Q.shieldBreakSlots[aW]==true
)end,onSelectAll=function()for aW=1,10 do Q.shieldBreakSlots[aW]=true end end,
onClear=function()for aW=1,10 do Q.shieldBreakSlots[aW]=false end end,
getDisplayText=function()local aW={}for aX=1,10 do if Q.shieldBreakSlots[aX]then
table.insert(aW,tostring(aX))end end return#aW==0 and'None'or(#aW==10 and
'All (1-10)'or table.concat(aW,','))end}aM.shieldBrokenDropdown=createDropdown{
parent=aV,title='After Break',pos=UDim2.fromOffset(8,82),size=UDim2.new(1,-16,0,
28),multi=true,getItems=getAbilitySlotChoices,isSelected=function(aW)return Q.
shieldBrokenSlots[aW]==true end,onToggle=function(aW)Q.shieldBrokenSlots[aW]=not
(Q.shieldBrokenSlots[aW]==true)end,onSelectAll=function()for aW=1,10 do Q.
shieldBrokenSlots[aW]=true end end,onClear=function()for aW=1,10 do Q.
shieldBrokenSlots[aW]=false end end,getDisplayText=function()local aW={}for aX=1
,10 do if Q.shieldBrokenSlots[aX]then table.insert(aW,tostring(aX))end end
return#aW==0 and'None'or(#aW==10 and'All (1-10)'or table.concat(aW,','))end}
mkLbl(aV,UDim2.fromOffset(10,118),UDim2.new(1,-20,1,-126),
'When Smart Cast is ON:\n\u{2022} Enemy has Shield/Guard -> casts Break Shield slots.\n\u{2022} Shield broken (or no shield) -> casts After Break slots.'
,Color3.fromRGB(147,197,253),11,true)do local aW,aX=createCard(aQ,UDim2.
fromOffset(0,0),UDim2.new(0.5,-4,1,0),true),createCard(aQ,UDim2.new(0.5,4,0,0),
UDim2.new(0.5,-4,1,0))createToggleRow(aW,'Auto Execute on Teleport',UDim2.
fromOffset(8,10),UDim2.new(1,-16,0,34),Q.autoExecuteOnTeleport,af.green,function
(aY)Q.autoExecuteOnTeleport=aY syncAutoExecuteSetup()V.Text=aY and
'  Auto-Execute Enabled'or'  Auto-Execute Disabled'end)createPrimaryButton(aW,
'Save All Settings Now',UDim2.fromOffset(8,52),UDim2.new(1,-16,0,30),af.accent,
function()local aY,aZ=saveConfig()V.Text=aY and'  Config saved!'or(
'  Save error: '..tostring(aZ))end)createPrimaryButton(aW,
'Queue Teleport Reload Now',UDim2.fromOffset(8,88),UDim2.new(1,-16,0,30),af.
control,function()V.Text=queueTeleportReload()and'  Queued reload!'or
'  queue_on_teleport unavailable'end)createDropdown{parent=aW,title='UI Scale',
pos=UDim2.fromOffset(8,124),size=UDim2.new(1,-16,0,28),multi=false,stateKey=
'uiScale',getItems=function()return P.UI_SCALE end,getDisplayText=function()
local aY=tonumber(Q.uiScale)or 0 return aY<=0 and'Auto (Fit)'or(math.floor(aY*
100+0.5)..'%')end,onToggle=function(aY)Q.uiScale=aY if Q.updateUiScale then Q.
updateUiScale()end saveConfig()end}mkLbl(aW,UDim2.fromOffset(10,160),UDim2.new(1
,-20,0,18),'Share / Import Full Config (JSON):',af.text,11,false,Enum.Font.
GothamBold)local aY=Instance.new('TextBox',aW)aY.Position,aY.Size,aY.
BackgroundColor3,aY.BackgroundTransparency,aY.TextColor3=UDim2.fromOffset(8,180)
,UDim2.new(1,-16,0,62),af.bg,0.34,af.text aY.PlaceholderText,aY.
PlaceholderColor3,aY.Text,aY.Font,aY.TextSize='Paste shared config JSON here...'
,af.muted,'',Enum.Font.Code,10 aY.MultiLine,aY.ClearTextOnFocus,aY.TextWrapped,
aY.TextXAlignment,aY.TextYAlignment=true,false,true,Enum.TextXAlignment.Left,
Enum.TextYAlignment.Top addCorner(aY,7)addStroke(aY,af.border,0.9)
createPrimaryButton(aW,'Export / Copy',UDim2.fromOffset(8,248),UDim2.new(0.5,-10
,0,28),af.accent,function()local aZ=Q.exportConfigJson()if aZ then aY.Text=aZ
local a_=setclipboard or toclipboard if type(a_)=='function'then pcall(a_,aZ)end
V.Text=type(a_)=='function'and'  Full config copied!'or'  Full config exported!'
end end)createPrimaryButton(aW,'Import & Apply',UDim2.new(0.5,2,0,248),UDim2.
new(0.5,-10,0,28),af.green,function()local aZ,a_=Q.importConfigJson(aY.Text)if
aZ then if Q.updateUiScale then Q.updateUiScale()end if aM.rebuildTaskPriorityUI
then aM.rebuildTaskPriorityUI()end if aM.rebuildRaidMapListUI then aM.
rebuildRaidMapListUI()end if aM.rebuildBoonListUI then aM.rebuildBoonListUI()end
if aM.rebuildMerchantOffersUI then aM.rebuildMerchantOffersUI()end if
updateLiveLabels then updateLiveLabels()end V.Text='  Config imported & saved!'
else V.Text='  Import failed: '..tostring(a_)end end)mkLbl(aW,UDim2.fromOffset(8
,282),UDim2.new(1,-16,0,8),'',af.muted,10)mkLbl(aX,UDim2.fromOffset(10,6),UDim2.
new(1,-20,0,22),'Task Priority (Drag rows to reorder, #1 = Top)',af.muted,11,
false,Enum.Font.GothamSemibold)aM.taskScroll=Instance.new('ScrollingFrame',aX)aM
.taskScroll.Position,aM.taskScroll.Size,aM.taskScroll.BackgroundColor3,aM.
taskScroll.BackgroundTransparency,aM.taskScroll.BorderSizePixel,aM.taskScroll.
ScrollBarThickness,aM.taskScroll.CanvasSize=UDim2.fromOffset(8,30),UDim2.new(1,-
16,1,-38),af.bg,0.36,0,4,UDim2.fromOffset(0,0)addCorner(aM.taskScroll,8)
addStroke(aM.taskScroll,af.border,0.9)end aM.taskRowWidgets={}aM.
refreshTaskPriorityStatus=function()for aW,aX in pairs(aM.taskRowWidgets or{})do
local aY=Q[aW]==true if aX.hnd and aX.hnd.Parent then aX.hnd.TextColor3=aY and
af.green or af.text end if aX.stLbl and aX.stLbl.Parent then aX.stLbl.Text=aY
and'ON'or'OFF'aX.stLbl.TextColor3=aY and af.green or af.muted end end end aM.
rebuildTaskPriorityUI=function()local aW=aM.taskScroll for aX,aY in ipairs(aW:
GetChildren())do if aY:IsA'Frame'then aY:Destroy()end end aM.taskRowWidgets={}
local aX,aY=Q.taskPriority,28 for aZ,a_ in ipairs(aX)do local a0=Instance.new(
'Frame',aW)a0.Position,a0.Size,a0.BackgroundColor3,a0.BorderSizePixel=UDim2.
fromOffset(4,(aZ-1)*(aY+4)+4),UDim2.new(1,-12,0,aY),af.control,0 addCorner(a0,6)
local a1=(Q.TASK_META and Q.TASK_META[a_])or a_ local a2=Instance.new(
'TextButton',a0)a2.Size,a2.BackgroundTransparency,a2.Text,a2.TextColor3,a2.Font,
a2.TextSize,a2.TextXAlignment=UDim2.new(1,-44,1,0),1,string.format(
'  ::  #%d  %s',aZ,a1),Q[a_]and af.green or af.text,Enum.Font.GothamSemibold,11,
Enum.TextXAlignment.Left local a3=mkLbl(a0,UDim2.new(1,-42,0,0),UDim2.
fromOffset(38,aY),Q[a_]and'ON'or'OFF',Q[a_]and af.green or af.muted,10,false,
Enum.Font.GothamBold,Enum.TextXAlignment.Right)aM.taskRowWidgets[a_]={hnd=a2,
stLbl=a3}a2.InputBegan:Connect(function(a4)if a4.UserInputType~=Enum.
UserInputType.MouseButton1 and a4.UserInputType~=Enum.UserInputType.Touch then
return end local a5,a6=aZ,aZ a0.BackgroundColor3=af.accent a0.ZIndex=20 local a7
,a8 a7=d.InputChanged:Connect(function(a9)if a9.UserInputType==Enum.
UserInputType.MouseMovement or a9.UserInputType==Enum.UserInputType.Touch then
local ba=math.clamp(math.floor(((a9.Position.Y-aW.AbsolutePosition.Y)+aW.
CanvasPosition.Y)/(aY+4))+1,1,#aX)if ba~=a6 then a6=ba a0.Position=UDim2.
fromOffset(4,(a6-1)*(aY+4)+4)end end end)a8=d.InputEnded:Connect(function(a9)if
a9.UserInputType==Enum.UserInputType.MouseButton1 or a9.UserInputType==Enum.
UserInputType.Touch then a7:Disconnect()a8:Disconnect()if a6~=a5 then local ba=
table.remove(aX,a5)table.insert(aX,a6,ba)saveConfig()end aM.
rebuildTaskPriorityUI()end end)end)end aW.CanvasSize=UDim2.fromOffset(0,#aX*(aY+
4)+8)end aM.rebuildTaskPriorityUI()local aW,aX=createCard(aS,UDim2.fromOffset(0,
0),UDim2.new(0.5,-4,1,0)),createCard(aS,UDim2.new(0.5,4,0,0),UDim2.new(0.5,-4,1,
0))createToggleRow(aW,'Black Screen (Disable 3D Render)',UDim2.fromOffset(8,10),
UDim2.new(1,-16,0,34),Q.afkBlackScreen,af.green,function(aY)Q.afkBlackScreen=aY
Q.applyAfkBlackScreen(aY)saveConfig()V.Text=aY and'  AFK Black Screen: ON'or
'  AFK Black Screen: OFF'end)createPrimaryButton(aW,'Reset AFK Stats',UDim2.
fromOffset(8,52),UDim2.new(1,-16,0,30),af.red,function()Q.resetAfkStats()V.Text=
'  AFK Stats Reset!'end)mkLbl(aW,UDim2.fromOffset(10,92),UDim2.new(1,-20,1,-100)
,
[[Disables 3D rendering and hides game UIs while keeping Zck Hub & AFK stats visible to save CPU/GPU across multiple Roblox tabs.

AFK time and farmed Gems / Gold / Raid Medals stay saved across server hops & teleports.]]
,af.muted,11,true)aM.afkBotSummaryLbl=mkLbl(aX,UDim2.fromOffset(12,12),UDim2.
new(1,-24,1,-24),
[[AFK Time: 00:00:00
Gems Farmed: +0
Gold Farmed: +0
Raid Medals: +0]],Color3.
fromRGB(147,197,253),13,true,Enum.Font.GothamSemibold)aM.afkBackdrop=Instance.
new('Frame',ao)aM.afkBackdrop.Name='ZckAfkBlackBackdrop'aM.afkBackdrop.Position=
UDim2.fromOffset(0,-80)aM.afkBackdrop.Size=UDim2.new(1,0,1,160)aM.afkBackdrop.
BackgroundColor3=Color3.fromRGB(10,12,16)aM.afkBackdrop.BackgroundTransparency=0
aM.afkBackdrop.BorderSizePixel=0 aM.afkBackdrop.Active=false aM.afkBackdrop.
Visible=false aM.afkBackdrop.ZIndex=-5 aM.afkStatsHud=Instance.new('Frame',ao)aM
.afkStatsHud.Name='ZckAfkStatsHud'aM.afkStatsHud.Position=UDim2.new(0,18,1,-134)
aM.afkStatsHud.Size=UDim2.fromOffset(270,116)aM.afkStatsHud.
BackgroundTransparency=1 aM.afkStatsHud.Visible=false aM.afkStatsHud.ZIndex=10
aM.afkStatsHudLbl=mkLbl(aM.afkStatsHud,UDim2.fromOffset(0,0),UDim2.new(1,0,1,0),
'AFK Time: 00:00:00\nGems: +0\nGold: +0\nRaid Medals: +0',af.text,15,true,Enum.
Font.GothamBold)aM.afkStatsHudLbl.TextStrokeTransparency=0.25 local function 
fmtCommas(aY)local aZ=tostring(math.floor(tonumber(aY)or 0))while true do local
a_,a0=aZ:gsub('^(-?%d+)(%d%d%d)','%1,%2')aZ=a_ if a0==0 then break end end
return aZ end function Q.applyAfkBlackScreen(aY)local aZ=game:GetService
'RunService'if aY then pcall(function()aZ:Set3dRenderingEnabled(false)end)Q.
afkLastTickAt=os.clock()if k then for a_,a0 in ipairs(k:GetChildren())do if a0:
IsA'ScreenGui'and a0~=ao and a0.Enabled then Q.afkHiddenGuis[a0]=true a0.Enabled
=false end end end if aM.afkBackdrop then aM.afkBackdrop.Visible=true end if aM.
afkStatsHud then aM.afkStatsHud.Visible=true end else pcall(function()aZ:
Set3dRenderingEnabled(true)end)for a_ in pairs(Q.afkHiddenGuis or{})do if a_ and
a_.Parent and a_:IsA'ScreenGui'then pcall(function()a_.Enabled=true end)end end
Q.afkHiddenGuis={}if aM.afkBackdrop then aM.afkBackdrop.Visible=false end if aM.
afkStatsHud then aM.afkStatsHud.Visible=false end end end function Q.
resetAfkStats()Q.afkSessionSeconds=0 Q.afkEarnedGems=0 Q.afkEarnedGold=0 Q.
afkEarnedMedals=0 local aY=getDataSnapshot()local aZ=aY and aY.Items or{}Q.
afkLastGems=tonumber(aZ.gems)or 0 Q.afkLastGold=tonumber(aZ.gold)or 0 Q.
afkLastMedals=tonumber(aZ.raid_medal)or 0 Q.afkLastTickAt=os.clock()saveConfig()
if Q.updateAfkStats then Q.updateAfkStats()end end function Q.updateAfkStats()
local aY=os.clock()local aZ=(Q.afkLastTickAt and Q.afkLastTickAt>0)and math.
clamp(aY-Q.afkLastTickAt,0,5)or 0 Q.afkLastTickAt=aY if Q.afkBlackScreen then Q.
afkSessionSeconds=(Q.afkSessionSeconds or 0)+aZ if k then for a_,a0 in ipairs(k:
GetChildren())do if a0:IsA'ScreenGui'and a0~=ao and a0.Enabled then Q.
afkHiddenGuis[a0]=true a0.Enabled=false end end end end local a_=
getDataSnapshot()if a_ and a_.Items then local a0=a_.Items local a1,a2,a3=
tonumber(a0.gems)or 0,tonumber(a0.gold)or 0,tonumber(a0.raid_medal)or 0 if Q.
afkBlackScreen then if Q.afkLastGems~=nil and a1>Q.afkLastGems then Q.
afkEarnedGems=(Q.afkEarnedGems or 0)+(a1-Q.afkLastGems)end if Q.afkLastGold~=nil
and a2>Q.afkLastGold then Q.afkEarnedGold=(Q.afkEarnedGold or 0)+(a2-Q.
afkLastGold)end if Q.afkLastMedals~=nil and a3>Q.afkLastMedals then Q.
afkEarnedMedals=(Q.afkEarnedMedals or 0)+(a3-Q.afkLastMedals)end end Q.
afkLastGems,Q.afkLastGold,Q.afkLastMedals=a1,a2,a3 end if Q.afkBlackScreen and(
aY-(Q.afkLastSaveAt or 0))>=5 then Q.afkLastSaveAt=aY saveConfig()end local a0=
math.floor(Q.afkSessionSeconds or 0)local a1=string.format('%02d:%02d:%02d',math
.floor(a0/3600),math.floor((a0%3600)/60),a0%60)local a2=string.format(
'AFK Time: %s\nGems: +%s\nGold: +%s\nRaid Medals: +%s',a1,fmtCommas(Q.
afkEarnedGems),fmtCommas(Q.afkEarnedGold),fmtCommas(Q.afkEarnedMedals))if aM.
afkStatsHudLbl then aM.afkStatsHudLbl.Text=a2 end if aM.afkBotSummaryLbl then aM
.afkBotSummaryLbl.Text=a2 end end if Q.afkBlackScreen then Q.
applyAfkBlackScreen(true)end local aY,aZ=createCard(aT,UDim2.fromOffset(0,0),
UDim2.new(0.5,-4,1,0)),createCard(aT,UDim2.new(0.5,4,0,0),UDim2.new(0.5,-4,1,0))
createToggleRow(aY,'Auto Send Webhook',UDim2.fromOffset(8,8),UDim2.new(1,-16,0,
30),Q.webhookEnabled,af.green,function(a_)Q.webhookEnabled=a_ saveConfig()V.Text
=a_ and'  Webhook Auto-Send: ON'or'  Webhook Auto-Send: OFF'end)createToggleRow(
aY,'Report Raid Drops',UDim2.fromOffset(8,42),UDim2.new(1,-16,0,30),Q.
webhookRaidDrops,af.amber,function(a_)Q.webhookRaidDrops=a_ saveConfig()V.Text=
a_ and'  Raid Drops Webhook: ON'or'  Raid Drops Webhook: OFF'end)mkLbl(aY,UDim2.
fromOffset(10,76),UDim2.new(1,-20,0,16),'Discord Webhook URL:',af.text,11,false,
Enum.Font.GothamBold)local a_=Instance.new('TextBox',aY)a_.Position,a_.Size,a_.
BackgroundColor3,a_.BackgroundTransparency,a_.TextColor3=UDim2.fromOffset(8,94),
UDim2.new(1,-16,0,46),af.bg,0.34,af.text a_.PlaceholderText,a_.PlaceholderColor3
,a_.Text,a_.Font,a_.TextSize='https://discord.com/api/webhooks/...',af.muted,
tostring(Q.webhookUrl or''),Enum.Font.Code,10 a_.MultiLine,a_.ClearTextOnFocus,
a_.TextWrapped,a_.TextXAlignment,a_.TextYAlignment=true,false,true,Enum.
TextXAlignment.Left,Enum.TextYAlignment.Top addCorner(a_,8)addStroke(a_,af.
border,0.9)a_.FocusLost:Connect(function()Q.webhookUrl=a_.Text:gsub('^%s+',''):
gsub('%s+$','')a_.Text=Q.webhookUrl saveConfig()end)createPrimaryButton(aY,
'Save Webhook URL',UDim2.fromOffset(8,146),UDim2.new(0.5,-10,0,28),af.accent,
function()Q.webhookUrl=a_.Text:gsub('^%s+',''):gsub('%s+$','')a_.Text=Q.
webhookUrl saveConfig()V.Text='  Webhook URL saved!'end)createPrimaryButton(aY,
'Test Webhook Now',UDim2.new(0.5,2,0,146),UDim2.new(0.5,-10,0,28),af.green,
function()Q.webhookUrl=a_.Text:gsub('^%s+',''):gsub('%s+$','')task.spawn(
function()Q.sendDiscordWebhook(true)end)end)mkLbl(aY,UDim2.fromOffset(10,184),
UDim2.new(0.58,-10,0,26),'Custom Interval (mins):',af.muted,11,false,Enum.Font.
GothamSemibold)local a0=Instance.new('TextBox',aY)a0.Position,a0.Size,a0.
BackgroundColor3,a0.BackgroundTransparency,a0.TextColor3=UDim2.new(0.58,2,0,182)
,UDim2.new(0.42,-10,0,28),af.bg,0.34,af.text local a1=math.max(0.2,(tonumber(Q.
webhookInterval)or 300)/60)a0.PlaceholderText,a0.PlaceholderColor3,a0.Text,a0.
Font,a0.TextSize='e.g. 5',af.muted,(a1%1==0 and tostring(math.floor(a1))or
string.format('%.1f',a1)),Enum.Font.GothamSemibold,11 a0.ClearTextOnFocus=false
addCorner(a0,6)addStroke(a0,af.border,0.9)a0.FocusLost:Connect(function()local
a2=tonumber(a0.Text)if not a2 or a2<0.2 then a2=5 end Q.webhookInterval=math.
max(10,math.floor(a2*60+0.5))local a3=Q.webhookInterval/60 a0.Text=(a3%1==0)and
tostring(math.floor(a3))or string.format('%.1f',a3)saveConfig()V.Text=
'  Webhook interval: '..a0.Text..'m'end)aM.webhookStatusLbl=mkLbl(aZ,UDim2.
fromOffset(12,12),UDim2.new(1,-24,1,-24),
'Webhook: OFF\nNext Send: -\nLast Status: Ready',Color3.fromRGB(147,197,253),12,
true,Enum.Font.GothamSemibold)function Q._fmtDropSummary(a2)if type(a2)~='table'
then return'None'end local a3={}for a4,a5 in pairs(a2)do table.insert(a3,string.
format('\u{2022} **%s**: +%s',tostring(a4),fmtCommas(a5)))end table.sort(a3)
return#a3>0 and table.concat(a3,'\n')or'None'end function Q._postDiscordEmbed(a2
,a3,a4,a5,a6)if Q.webhookSending then return false end local a7=tostring(Q.
webhookUrl or''):gsub('^%s+',''):gsub('%s+$','')if not a7:match'^https?://'then
Q.webhookLastStatus='Invalid URL'if a5 and Q.restoreIdentity then Q.
restoreIdentity()V.Text='  Webhook: Invalid URL'end return false end local a8=
request or http_request or(syn and syn.request)or(http and http.request)if type(
a8)~='function'then Q.webhookLastStatus='No HTTP request API'if a5 and Q.
restoreIdentity then Q.restoreIdentity()V.Text='  Webhook: HTTP unsupported'end
return false end Q.webhookSending=true local a9={username='Zck Hub | ACX',embeds
={{title=a2,color=a3,fields=a4,footer={text=os.date
'Zck Hub \u{2022} %Y-%m-%d %H:%M:%S'}}}}local ba,bb=pcall(i.JSONEncode,i,a9)
local W,X=false if ba and type(bb)=='string'then W,X=pcall(a8,{Url=a7,Method=
'POST',Headers={['Content-Type']='application/json'},Body=bb})end Q.
webhookSending=false if Q.restoreIdentity then Q.restoreIdentity()end local Y=
type(X)=='table'and tonumber(X.StatusCode or X.Status)or nil if W and(Y==nil or(
Y>=200 and Y<300))then if a6 then Q.lastWebhookUnix=os.time()end Q.
webhookLastStatus='Sent OK ('..os.date'%H:%M:%S'..')'saveConfig()if V and a5
then pcall(function()V.Text=a5 end)end return true else Q.webhookLastStatus=
'Error '..tostring(Y or X or'failed')return false end end function Q.
sendRaidDropsWebhook(a2,a3)local a4=tostring(Q.raidBaseId or'Raid')local a5={{
name='Player',value=tostring(j.Name),inline=true},{name='Raid / Outcome',value=
string.format('%s (Tier %s \u{2022} %s)',a4,tostring(Q.raidTier or 1),tostring(
a3 or'Cleared')),inline=true},{name='Items Dropped',value=Q._fmtDropSummary(a2),
inline=false}}return Q._postDiscordEmbed('Anime Champions X \u{2014} Raid Drops'
,3066993,a5,'  Raid drops webhook sent!',false)end function Q.sendDiscordWebhook
(a2)local a3=getDataSnapshot()local a4=(a3 and a3.Items)or{}local a5=math.floor(
Q.afkSessionSeconds or 0)local a6=string.format('%02d:%02d:%02d',math.floor(a5/
3600),math.floor((a5%3600)/60),a5%60)local a7={{name='Player',value=tostring(j.
Name),inline=true},{name='World / Mode',value=string.format('%s (%s)',tostring(j
:GetAttribute'OverworldWorldId'or'-'),tostring(workspace:GetAttribute
'GamemodeId'or'overworld')),inline=true},{name='Gems',value=fmtCommas(a4.gems or
0),inline=true},{name='Gold',value=fmtCommas(a4.gold or 0),inline=true},{name=
'Raid Medals',value=fmtCommas(a4.raid_medal or 0),inline=true},{name=
'Trait Tokens',value=fmtCommas(a4.trait_tokens or 0),inline=true},{name=
'AFK Time',value=a6,inline=true},{name='AFK Farmed',value=string.format(
'+%s Gems | +%s Gold | +%s Medals',fmtCommas(Q.afkEarnedGems),fmtCommas(Q.
afkEarnedGold),fmtCommas(Q.afkEarnedMedals)),inline=false},{name=
'Raid Drops (Session)',value=Q._fmtDropSummary(Q.raidSessionDrops),inline=false}
}return Q._postDiscordEmbed(a2 and'Anime Champions X \u{2014} Webhook Test'or
'Anime Champions X \u{2014} 5m Status Report',693759,a7,a2 and
'  Webhook test sent!'or'  Webhook 5m report sent!',true)end end local function 
updateLiveLabels()if Q.updateAfkStats then Q.updateAfkStats()end if not(ax.
Visible and aF.Visible)then return end aM.farmWorldDropdown.refresh()aM.
questMapDropdown.refresh()aM.bossWorldDropdown.refresh()aM.enemyDropdown.
refresh()aM.questlineDropdown.refresh()aM.abilitySlotDropdown.refresh()aM.
shieldBreakDropdown.refresh()aM.shieldBrokenDropdown.refresh()aM.bannerDropdown.
refresh()aM.stopTargetDropdown.refresh()aM.unitDrop.refresh()aM.traitUnitDrop.
refresh()if aM.refreshTaskPriorityStatus then aM.refreshTaskPriorityStatus()end
if aM.webhookStatusLbl then local aN=math.max(10,tonumber(Q.webhookInterval)or
300)local aO=math.max(0,aN-(os.time()-(tonumber(Q.lastWebhookUnix)or 0)))aM.
webhookStatusLbl.Text=string.format(
'Auto Send: %s\nNext Send: %s\nLast Status: %s\n\nIncludes:\n\u{2022} Player, World & Gamemode\n\u{2022} Gems, Gold, Raid Medals, Tokens\n\u{2022} AFK Time & Farmed Totals'
,Q.webhookEnabled and'ON'or'OFF',Q.webhookEnabled and string.format('%d:%02d',
math.floor(aO/60),aO%60)or'-',tostring(Q.webhookLastStatus or'Ready'))end local
aN=parseQuestObjectives()aM.questPreviewLbl.Text=#aN>0 and('Quest: '..aN[1].text
)or'Quest: (none detected)'local aO=Q.bossCooldownEnd-os.clock()aM.
bossCooldownLabel.Text=aO>0 and('  Cooldown: '..formatSeconds(aO))or
'  Cooldown: Ready!'aM.bossCooldownLabel.TextColor3=aO>0 and Color3.fromRGB(240,
185,95)or Color3.fromRGB(115,225,145)aM.worldInfoLbl.Text=string.format(
'World: %s\nMode: %s\nPlaceId: %d',tostring(j:GetAttribute'OverworldWorldId'or
'-'),tostring(workspace:GetAttribute'GamemodeId'or'overworld'),game.PlaceId)aM.
serverInfoLbl.Text=string.format(
[[Current Place: %d
Current Job: %s

Pre-Run Job: %s

Saved Private: %s]],game.
PlaceId,game.JobId~=''and game.JobId:sub(1,16)..'...'or'-',Q.preRunJobId~=''and
Q.preRunJobId:sub(1,16)..'...'or'-',Q.savedServerJobId~=''and Q.savedServerJobId
:sub(1,16)..'...'or'-')local aP=getDataSnapshot()if aP then local aQ=aP.Items or
{}local aR=0 for aS in pairs(aP.Champions or{})do aR=aR+1 end aM.summonGemsLbl.
Text=string.format('Gems: %d | Units: %d',aQ.gems or 0,aR)aM.merchBalanceLbl.
Text=Q.getMerchantCostSummary()if aM.unitStatInfoLbl then local aS,aT=aQ.
stat_reroll or 0,aQ.stat_lock or 0 local aU=Q.unitSelectedUid local aV=aU and aP
.Champions and aP.Champions[aU]if aV then local aW=getChampionInfo(aV.id)local
aX,aY,aZ=getChampStatGrades(aV)aM.unitStatInfoLbl.Text=string.format(
'Stat Rerolls: %d | Locks: %d\n%s\nSTR: %s | SPI: %s | VIT: %s',aS,aT,aW,aX,aY,
aZ)else aM.unitStatInfoLbl.Text=string.format(
'Stat Rerolls: %d | Locks: %d\nUnit: None selected',aS,aT)end end if aM.
unitTraitInfoLbl then local aS,aT=aQ.trait_tokens or 0,aQ.holiday_trait_tokens
or 0 local aU=Q.traitUnitUid local aV=aU and aP.Champions and aP.Champions[aU]if
aV then local aW=getChampionInfo(aV.id)local aX=tostring(getChampTrait(aV,1)or
'None')local aY=tostring(getChampTrait(aV,2)or'None')aM.unitTraitInfoLbl.Text=
string.format('Tokens: %d | Holiday: %d\n%s\nSlot 1: %s\nSlot 2: %s',aS,aT,aW,aX
,aY)else aM.unitTraitInfoLbl.Text=string.format(
'Tokens: %d | Holiday: %d\nTrait Unit: None selected',aS,aT)end end end aM.
summonStartBtn.Text='Fast Auto Summon: '..(Q.autoSummon and'ON'or'OFF')aM.
summonStartBtn.BackgroundColor3=Q.autoSummon and af.green or af.red if aM.
statRollBtn then aM.statRollBtn.Text='Auto Reroll Stats: '..(Q.autoStatReroll
and'ON'or'OFF')aM.statRollBtn.BackgroundColor3=Q.autoStatReroll and af.green or
af.red end if aM.traitRollBtn then aM.traitRollBtn.Text='Auto Roll Trait: '..(Q.
autoTraitReroll and'ON'or'OFF')aM.traitRollBtn.BackgroundColor3=Q.
autoTraitReroll and af.green or af.red end end local aN,aO=false,false aE.
MouseButton1Click:Connect(function()closeActiveDropdown()aN=not aN aF.Visible=
not aN uiTween(ax,0.16,{Size=aN and UDim2.fromOffset(av,40)or UDim2.fromOffset(
av,aw)})end)U.MouseButton1Click:Connect(function()aO=not aO uiTween(ax,0.16,{
BackgroundTransparency=aO and 0.3 or 0.16})uiTween(aG,0.16,{
BackgroundTransparency=aO and 0.42 or 0.28})end)local function shutdownHub(aP)
closeActiveDropdown()Q.running=false Q.autoFarm=false Q.fullAutoQuest=false Q.
autoGetQuests=false Q.autoBoss=false Q.autoSummon=false Q.autoTraitReroll=false
Q.autoStatReroll=false Q.autoEquipBestBase=false Q.autoRaid=false Q.autoStage=
false Q.autoTower=false if Q.applyAfkBlackScreen then Q.applyAfkBlackScreen(
false)end cancelActiveTween()if aP then retreatUnits()end for aQ,aR in ipairs(Q.
connections)do pcall(function()aR:Disconnect()end)end pcall(function()ao:
Destroy()end)end do local aP=(getgenv and getgenv())or _G aP.__ACX_SHUTDOWN=
function()shutdownHub(false)end end aD.MouseButton1Click:Connect(function()
shutdownHub(true)end)table.insert(Q.connections,d.InputBegan:Connect(function(aP
,aQ)if not aQ and aP.KeyCode==Enum.KeyCode.RightShift then closeActiveDropdown()
ax.Visible=not ax.Visible end end))do local aP,aQ,aR,aS=false,false table.
insert(Q.connections,aA.InputBegan:Connect(function(aT)if aT.UserInputType==Enum
.UserInputType.MouseButton1 or aT.UserInputType==Enum.UserInputType.Touch then
aP=true aQ=false aR=aT.Position aS=aA.Position end end))table.insert(Q.
connections,d.InputChanged:Connect(function(aT)if aP and(aT.UserInputType==Enum.
UserInputType.MouseMovement or aT.UserInputType==Enum.UserInputType.Touch)then
local aU=aT.Position-aR if aU.Magnitude>6 then aQ=true end aA.Position=UDim2.
new(aS.X.Scale,aS.X.Offset+aU.X,aS.Y.Scale,aS.Y.Offset+aU.Y)end end))table.
insert(Q.connections,d.InputEnded:Connect(function(aT)if aP and(aT.UserInputType
==Enum.UserInputType.MouseButton1 or aT.UserInputType==Enum.UserInputType.Touch)
then aP=false if not aQ then closeActiveDropdown()ax.Visible=not ax.Visible end
end end))end do local aP,aQ,aR table.insert(Q.connections,aB.InputBegan:Connect(
function(aS)if aS.UserInputType==Enum.UserInputType.MouseButton1 or aS.
UserInputType==Enum.UserInputType.Touch then closeActiveDropdown()aP=true aQ=aS.
Position aR=ax.Position end end))table.insert(Q.connections,d.InputChanged:
Connect(function(aS)if aP and(aS.UserInputType==Enum.UserInputType.MouseMovement
or aS.UserInputType==Enum.UserInputType.Touch)then local aT=(aS.Position-aQ)/
math.max(ay.Scale,0.5)ax.Position=UDim2.new(aR.X.Scale,aR.X.Offset+aT.X,aR.Y.
Scale,aR.Y.Offset+aT.Y)end end))table.insert(Q.connections,d.InputEnded:Connect(
function(aS)if aS.UserInputType==Enum.UserInputType.MouseButton1 or aS.
UserInputType==Enum.UserInputType.Touch then aP=false end end))end aM.
rebuildBoonListUI()updateLiveLabels()do local aP=c:FindFirstChild'Network'local
aQ=aP and aP:FindFirstChild'ChristmasGifts_Appeared'if aQ and aQ:IsA
'RemoteEvent'then table.insert(Q.connections,aQ.OnClientEvent:Connect(function(
aR)Q.christmasGiftArea=aR Q.lastChristmasGiftCheck=0 end))end end function Q.
fastStep()if not Q.running then return end if Q.restoreIdentity then Q.
restoreIdentity()end if Q.skipAnimation and Q.autoSummon then
dismissBannerCutsceneOverlay()end if Q.towerAutoClaim then Q.
dismissResourcesGetPopup(V)end if Q.autoSummon and(os.clock()-Q.lastSummonTime)
>=Q.summonDelay then Q.lastSummonTime=os.clock()runOneSummon(V)end if Q.
autoTraitReroll and not Q._traitBusy and(os.clock()-Q.lastTraitTime)>=0.18 then
Q.lastTraitTime=os.clock()Q._traitBusy=true task.spawn(function()pcall(
runTraitRerollStep,V)Q._traitBusy=false end)end if Q.autoStatReroll and not Q.
_statBusy and(os.clock()-Q.lastStatTime)>=0.25 then Q.lastStatTime=os.clock()Q.
_statBusy=true task.spawn(function()pcall(runStatRerollStep,V)Q._statBusy=false
end)end if Q.autoEquipBestBase and(os.clock()-Q.lastEquipCheck)>=3 then Q.
lastEquipCheck=os.clock()equipBestBaseStatsAction(V,true)end if Q.
autoBuyMerchants and(os.clock()-Q.lastMerchantCheck)>=5 then Q.lastMerchantCheck
=os.clock()runAutoBuyMerchants(V,false)end if Q.autoClaimRewards and(os.clock()-
Q.lastRewardCheck)>=6 then Q.lastRewardCheck=os.clock()runAutoClaimRewards(V,
false)end end task.spawn(function()while Q.running do local aP,aQ=xpcall(Q.
fastStep,debug.traceback)if not aP then warn('[ACX FastLoop]',aQ)task.wait(0.5)
end task.wait((Q.autoSummon or Q.autoTraitReroll or Q.autoStatReroll)and 0.05 or
0.25)end end)do local function fire(aP,...)local aQ=c:FindFirstChild'Network'
local aR=aQ and aQ:FindFirstChild(aP)if aR then aR:FireServer(...)end end
function Q.defenseStep()if workspace:GetAttribute'GamemodeId'=='defense'then if
handleMatchResultsVote(V,'retry',5)then return end if(os.clock()-(Q.
lastWaveRequest or 0))>=5 then Q.lastWaveRequest=os.clock()fire
'Defense_RequestNextWave'end local aP,aQ,aR=getCharacterParts()local aS=aR and
findNearestInstanceEnemy(aR.Position,false)if aS then engageWaveEnemy(aS,V,
'Defense:')end elseif(workspace:GetAttribute'GamemodeId'or'overworld')==
'overworld'and(os.clock()-(Q.lastDefenseQueue or 0))>=20 then Q.lastDefenseQueue
=os.clock()V.Text='  Defense: starting solo run...'fire('Lobby_SetChosenDefense'
,nil)task.wait(2)if Q.autoDefense and Q.running then fire('Lobby_SetReady',true)
end end end task.spawn(function()while Q.running do if Q.autoDefense then local
aQ,aR=xpcall(Q.defenseStep,debug.traceback)if not aQ then warn('[ACX Defense]',
aR)task.wait(1)end end task.wait(0.25)end end)end Q._lastUiRefresh=0 function Q.
mainStep()if not Q.running then return end if Q.restoreIdentity then Q.
restoreIdentity()end if(os.clock()-(Q._lastUiRefresh or 0))>=1.2 then Q.
_lastUiRefresh=os.clock()local aQ,aR=xpcall(updateLiveLabels,debug.traceback)if
not aQ then warn('[ACX UI]',aR)end end if Q.webhookEnabled and not Q.
webhookSending and type(Q.webhookUrl)=='string'and Q.webhookUrl:match
'^https?://'and(os.time()-(tonumber(Q.lastWebhookUnix)or 0))>=(Q.webhookInterval
or 300)then Q.lastWebhookUnix=os.time()task.spawn(function()Q.
sendDiscordWebhook(false)end)end if Q.autoClaimFinishedQuests and(os.clock()-Q.
lastClaimQuestCheck)>=2 then Q.lastClaimQuestCheck=os.clock()local aQ,aR=xpcall(
autoClaimFinishedQuestsAction,debug.traceback)if not aQ then warn(
'[ACX QuestClaim]',aR)end end local aQ=workspace:GetAttribute'GamemodeId'or
'overworld'if Q.autoRaid or Q.autoStage or Q.autoTower or(Q.fullAutoQuest and Q.
includeStageQuests)then local aR,aS=xpcall(function()stepAutoRaidAndStage(V)end,
debug.traceback)if not aR then warn('[ACX RaidStep]',aS)end end if not Q.running
then return end if Q.restoreIdentity then Q.restoreIdentity()end if aQ==
'overworld'then if Q.syncRaidCooldown then Q.syncRaidCooldown(true)end local aR=
Q.getActivePriorityTask and Q.getActivePriorityTask(true)or nil local aS=Q.
autoRaid and(Q.raidCooldownEnd or 0)>os.clock()if aS and Q.raidWaitFallbackFarm
and not Q.raidWaitWarped then Q.warpToChampionCity(V)end local aT=(aR~=
'autoRaid'and aR~='autoStage'and aR~='autoTower')or(aR=='autoRaid'and Q.
raidNoOfferedMatch and Q.raidWaitFallbackFarm~=false)if aS and Q.
raidWaitFallbackFarm==false then aT=false aR=nil end if Q.restoreIdentity then Q
.restoreIdentity()end if aM.raidCooldownLbl then pcall(function()if aS then
local aU=math.max(0,math.ceil(Q.raidCooldownEnd-os.clock()))aM.raidCooldownLbl.
Text=string.format('Raid Wait: %d:%02d%s',math.floor(aU/60),aU%60,aT and(' -> '
..tostring(aR or'Idle'))or'')aM.raidCooldownLbl.TextColor3=af.amber elseif Q.
autoRaid and Q.raidNoOfferedMatch then aM.raidCooldownLbl.Text=string.format(
'Raid: No Match%s',aT and(' -> '..tostring(aR or'Idle'))or'')aM.raidCooldownLbl.
TextColor3=af.amber else aM.raidCooldownLbl.Text='Raid Status: Ready'aM.
raidCooldownLbl.TextColor3=af.muted end end)end if aT and Q.autoChristmasGifts
and not Q.isDoingBossRun and not Q.isDoingQuestAction and(Q.christmasGiftArea or
(os.clock()-(Q.lastChristmasGiftCheck or 0))>=3)then Q.lastChristmasGiftCheck=os
.clock()Q.claimChristmasGiftsInOverworld(V)end if aT and Q.autoOpenChests and
not Q.isDoingBossRun and not Q.isDoingQuestAction and(os.clock()-Q.
lastChestCheck)>=2.5 then Q.lastChestCheck=os.clock()openEligibleChests(
resolveWorldName(Q.farmWorld),Q.openKeyChests,V)end if aR=='autoBoss'and Q.
autoBoss and not Q.isDoingBossRun and not Q.isDoingQuestAction and os.clock()>=Q
.bossCooldownEnd then runOverworldBossCycle(V)end if aT and Q.autoGetQuests and
not Q.isDoingQuestAction and not Q.isDoingBossRun and(os.clock()-Q.
lastQuestCheck)>=Q.questCheckInterval then Q.lastQuestCheck=os.clock()
runAutoGetQuests(V)end end local aR=(aQ=='overworld'and Q.getActivePriorityTask)
and Q.getActivePriorityTask(true)or nil if aQ=='overworld'and(aR=='autoFarm'or
aR=='fullAutoQuest')and(not((Q.autoRaid and(Q.raidCooldownEnd or 0)>os.clock())
and Q.raidWaitFallbackFarm==false))and(Q.autoFarm or Q.fullAutoQuest)and not Q.
isDoingQuestAction and not Q.isDoingBossRun then local aS,aT,aU=
getCharacterParts()if aS and aU then local aV,aW,aX,aY=false,false if Q.
fullAutoQuest then local aZ=parseQuestObjectives()if#aZ==0 then V.Text=
'  No active quest, talking to NPC...'runAutoGetQuests(V)aW=true else for a_,a0
in ipairs(aZ)do if a0.kind=='turn_in'and executeFullQuestObjective(a0,V)then aW=
true break end end if not aW then for a_,a0 in ipairs(aZ)do if a0.kind~='combat'
and a0.kind~='turn_in'and(a0.kind~='stage'or(Q.includeStageQuests and not(a0.
text:lower():find'raid'and not Q.autoRaid)))and executeFullQuestObjective(a0,V)
then aW=true break end end end if not aW then for a_,a0 in ipairs(aZ)do if a0.
kind=='combat'or a0.kind=='boss'or a0.kind=='flag'then local a1,a2,a3,a4=
getBestTarget(aU.Position,a0.keywords,false)if a1 or a4 then aX=a0.keywords aY=
a0.worldId break end end end if not aX then for a_,a0 in ipairs(aZ)do if a0.kind
=='combat'or a0.kind=='boss'then aX=a0.keywords aY=a0.worldId aV=a0.anyWorldMob
==true break end end end end end end if not aW then local aZ=resolveWorldName(Q.
farmWorld)if Q.fullAutoQuest and aY and Q.autoWorldTravel then Q.
huntingMiniBossWorld=nil ensureWorldTravel(aY,V)aZ=aY elseif(Q.
prioritizeOverworldBoss or Q.hopForMiniBoss)and Q.autoFarm and not Q.
fullAutoQuest then Q.updateSpiritUserRespawnFromMarkers()local a_=
getLiveBossCampWorld()if(not a_)and Q.huntingMiniBossWorld and Q.
lastMiniBossTarget then local a0=Q.huntingMiniBossWorld V.Text=
'  Spirit User killed! Claiming chest...'task.wait(0.9)openEligibleChests(a0,Q.
openKeyChests,V)Q.updateSpiritUserRespawnFromMarkers()if not Q.
spiritUserRespawnAt then Q.spiritUserRespawnAt=os.time()+120 end Q.
huntingMiniBossWorld=nil Q.lastMiniBossTarget=nil end if(not a_)and Q.
prioritizeOverworldBoss and Q.autoWorldTravel and aZ~='city'and(not Q.
spiritUserRespawnAt or os.time()>=Q.spiritUserRespawnAt)and(os.clock()-(Q.
lastSpiritCheckAt or 0))>=15 then Q.lastSpiritCheckAt=os.clock()V.Text=
'  Checking Spirit User in Curse City...'ensureWorldTravel('city',V)task.wait(
0.6)Q.updateSpiritUserRespawnFromMarkers()a_=getLiveBossCampWorld()if not a_ and
not Q.spiritUserRespawnAt then Q.spiritUserRespawnAt=os.time()+120 end end if a_
then Q.huntingMiniBossWorld=a_ aZ=a_ else Q.huntingMiniBossWorld=nil end if Q.
autoWorldTravel then ensureWorldTravel(aZ,V)end elseif Q.autoFarm and Q.
autoWorldTravel then Q.huntingMiniBossWorld=nil ensureWorldTravel(aZ,V)end local
a_,a0,a1=Q.currentTarget,false local a3 if(Q.prioritizeOverworldBoss or Q.
hopForMiniBoss)and Q.autoFarm and not Q.fullAutoQuest then a3=
findLiveOverworldCampBoss(aZ)if a3 then Q.sawMiniBossAt=os.clock()Q.
lastMiniBossTarget=a3 if a_~=a3 then a_=nil end else if Q.lastMiniBossTarget and
a_==Q.lastMiniBossTarget then a_=nil Q.currentTarget=nil Q.clickedTarget=nil
cancelActiveTween()end Q.lastMiniBossTarget=nil if Q.hopForMiniBoss and(os.
clock()-Q.scriptLoadedAt)>=6 then if not Q.sawMiniBossAt or(os.clock()-Q.
sawMiniBossAt)>=6.5 then openEligibleChests(aZ,Q.openKeyChests,V)if
hopToNextPublicServer(V)then aW=true end end end end end local a4,a5,a6,a7=
scanEcsUnits()local a8=next(a4)~=nil local a9=isEnemyAlive(a_)and not a7[a_]and(
not a8 or a4[a_]~=nil)if not aW and not a9 then Q.currentTarget=nil Q.
clickedTarget=nil a_,a6,a0,a1=getBestTarget(aU.Position,aX,(not Q.fullAutoQuest)
or Q.autoFarm or aV)Q.currentTarget=a_ end if a_ then local ba=a_:FindFirstChild
'HumanoidRootPart'or a_.PrimaryPart if ba then local bb=CFrame.lookAt((ba.CFrame
*CFrame.new(0,Q.offsetY,Q.offsetZ)).Position,ba.Position)local W=(aU.Position-ba
.Position).Magnitude if Q.clickedTarget==a_ and W>math.max(Q.engageRange*2,35)
then Q.clickedTarget=nil end if Q.clickedTarget~=a_ then V.Text=string.format(
'  %sMoving: %s (%.1f)',a0 and'[Quest] 'or'',a_.Name,W)moveToCFrame(aU,bb,false)
if W<=Q.engageRange or Q.moveMode=='Instant'then cancelActiveTween()
engageEnemyModel(a_,ba)Q.clickedTarget=a_ elseif W<=100 then engageEnemyModel(a_
,ba)end else V.Text=string.format('  Waiting for %s to die...',a_.Name)if W>Q.
engageRange then moveToCFrame(aU,bb,false)else cancelActiveTween()end
engageEnemyModel(a_,ba)if Q.autoAbilities and(os.clock()-Q.lastAbilityTime)>=Q.
abilityInterval then Q.lastAbilityTime=os.clock()useChampionAbilities()end end
end elseif a1 then V.Text=string.format('  [Quest] Moving to camp: %s',a1.
campName)moveToCFrame(aU,CFrame.new(a1.position+Vector3.new(0,0,6)),false)else
cancelActiveTween()V.Text=Q.fullAutoQuest and'  Quest target not found'or
'  No matching enemies in filter'end end else cancelActiveTween()V.Text=
'  Waiting for character...'end end end task.spawn(function()while Q.running do
local aQ,aR=xpcall(Q.mainStep,debug.traceback)if not aQ then warn(
'[ACX MainLoop]',aR)task.wait(0.5)end task.wait(0.15)end end)