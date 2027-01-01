local modinfo = {
	name = "Journeywar",
	shortname = "JW",
	game = "Journeywar",
	shortgame = "JW",
	description = "Combine vs Exobiotics ",
	url = "http://springrts.com/phpbb/viewtopic.php?f=69&t=23275",
	version = '$VERSION',
	modtype = "1",
	--Perfectionism is the death of good things
	depend = {
		"cursors.sdz",
		"Spring content v1"
	}
}

-- Release packages substitute the token above. A source checkout also
-- needs a concrete version so Recoil can find it by the same game name.
if modinfo.version == ('$' .. 'VERSION') then
    modinfo.version = '149.0'
end

return modinfo
