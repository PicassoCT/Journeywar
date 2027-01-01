local unitName = "jbeanstalkunroot"
local unitDef = {
	name = "Unroot Beanstalk",
	Description = "Place a marker to uproot. Switch the mobile Beanstalk off to take root again. <Ability>",
	objectName = "emptyObjectIsEmpty.s3o",
	script = "upgrade_token.lua",
	buildPic = "jbeanstalkunroot.png",
	--cost
	maxdamage=1050,
	nanocolor=[[0 0.9 0.9]],
	selfDestructAs ="defaultweapon",
	explodeAs = "defaultweapon",
	FootprintX = 10,
	FootprintZ = 10,
	
	customParams = {},
	sfxtypes = {
		explosiongenerators = {
			"custom:cbuildCubeDisolveSfx",
			
			
			
		},
	},
	
	
}
return lowerkeys({ [unitName] = unitDef })