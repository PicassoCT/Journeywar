include "createCorpse.lua"
include "lib_OS.lua"
include "lib_UnitScript.lua" 
include "lib_Animation.lua"

include "lib_Build.lua" 


-- Animation rig, gait, equipment and Recoil weapon callbacks.
local spPlaySoundFile=Spring.PlaySoundFile

--<PIECES>
overArmour={}
overArmour[1]={}

overArmour[2]={}

overArmour[3]={}


Legg4={}

ForwardHIP = piece"ForwardHIP"
Legg4[#Legg4+1]={}
Legg4[#Legg4]= ForwardHIP
TR42 = piece"TR42"
Legg4[#Legg4+1]={}
Legg4[#Legg4]= TR42
TR45 = piece"TR45"
Legg4[#Legg4+1]={}
Legg4[#Legg4]= TR45
TR48 = piece"TR48"
Legg4[#Legg4+1]={}
Legg4[#Legg4]= TR48
LS10 = piece"LS10"
Legg4[#Legg4+1]={}
Legg4[#Legg4]= LS10
L49 = piece"L49"
Legg4[#Legg4+1]={}
Legg4[#Legg4]= L49
LK09 = piece"LK09"
Legg4[#Legg4+1]={}
Legg4[#Legg4]= LK09
LL51 = piece"LL51"
Legg4[#Legg4+1]={}
Legg4[#Legg4]= LL51
LSK10 = piece"LSK10"
Legg4[#Legg4+1]={}
Legg4[#Legg4]= LSK10
LLL50 = piece"LLL50"
Legg4[#Legg4+1]={}
Legg4[#Legg4]= LLL50
LF3 = piece"LF3"
Legg4[#Legg4+1]={}
Legg4[#Legg4]= LF3
cleanFoot3 = piece"cleanFoot3"
Legg4[#Legg4+1]={}
Legg4[#Legg4]= cleanFoot3



Legg3={}
ForwardHIP = piece"ForwardHIP"
Legg3[#Legg3+1]={}
Legg3[#Legg3]= ForwardHIP
LS09 = piece"LS09"
Legg3[#Legg3+1]={}
Legg3[#Legg3]= LS09
L56 = piece"L56"
Legg3[#Legg3+1]={}
Legg3[#Legg3]= L56
LK10 = piece"LK10"
Legg3[#Legg3+1]={}
Legg3[#Legg3]= LK10
LL55 = piece"LL55"
Legg3[#Legg3+1]={}
Legg3[#Legg3]= LL55
LSK09 = piece"LSK09"
Legg3[#Legg3+1]={}
Legg3[#Legg3]= LSK09
LLL55 = piece"LLL55"
Legg3[#Legg3+1]={}
Legg3[#Legg3]= LLL55

LF09 = piece"LF09"
Legg3[#Legg3+1]={}
Legg3[#Legg3]= LF09
cleanFoot2 = piece"cleanFoot2"
Legg3[#Legg3+1]={}
Legg3[#Legg3]= cleanFoot2



Legg5={}

TRBACK = piece"TRBACK"
Legg5[#Legg5+1]={}
Legg5[#Legg5]= TRBACK
TR52 = piece"TR52"
Legg5[#Legg5+1]={}
Legg5[#Legg5]= TR52
TR55 = piece"TR55"
Legg5[#Legg5+1]={}
Legg5[#Legg5]= TR55
TR56 = piece"TR56"
Legg5[#Legg5+1]={}
Legg5[#Legg5]= TR56
TR57 = piece"TR57"
Legg5[#Legg5+1]={}
Legg5[#Legg5]= TR57
TR58 = piece"TR58"
Legg5[#Legg5+1]={}
Legg5[#Legg5]= TR58
LS11 = piece"LS11"
Legg5[#Legg5+1]={}
Legg5[#Legg5]= LS11
L64 = piece"L64"
Legg5[#Legg5+1]={}
Legg5[#Legg5]= L64
LK11 = piece"LK11"
Legg5[#Legg5+1]={}
Legg5[#Legg5]= LK11
LL60 = piece"LL60"
Legg5[#Legg5+1]={}
Legg5[#Legg5]= LL60
LSK11 = piece"LSK11"
Legg5[#Legg5+1]={}
Legg5[#Legg5]= LSK11
LLL63 = piece"LLL63"
Legg5[#Legg5+1]={}
Legg5[#Legg5]= LLL63

LF11 = piece"LF11"
Legg5[#Legg5+1]={}
Legg5[#Legg5]= LF11
cleanFoot4 = piece"cleanFoot4"
Legg5[#Legg5+1]={}
Legg5[#Legg5]= cleanFoot4


Legg6={}
LS12 = piece"LS12"
Legg6[#Legg6+1]={}
Legg6[#Legg6]= LS12
L57 = piece"L57"
Legg6[#Legg6+1]={}
Legg6[#Legg6]= L57
LK12 = piece"LK12"
Legg6[#Legg6+1]={}
Legg6[#Legg6]= LK12
LL64 = piece"LL64"
Legg6[#Legg6+1]={}
Legg6[#Legg6]= LL64
LSK12 = piece"LSK12"
Legg6[#Legg6+1]={}
Legg6[#Legg6]= LSK12
LLL58 = piece"LLL58"
Legg6[#Legg6+1]={}
Legg6[#Legg6]= LLL58
LF12 = piece"LF12"
Legg6[#Legg6+1]={}
Legg6[#Legg6]= LF12
cleanFoot5 = piece"cleanFoot5"
Legg6[#Legg6+1]={}
Legg6[#Legg6]= cleanFoot5

------------------------------------------------------------------------------

Leg1={}
L44 = piece"L44"
Leg1[#Leg1+1]={}
Leg1[#Leg1]= L44
LL40 = piece"LL40"
Leg1[#Leg1+1]={}
Leg1[#Leg1]= LL40
LLL41 = piece"LLL41"
Leg1[#Leg1+1]={}
Leg1[#Leg1]= LLL41

Leg2={}
LLL45 = piece"LLL45"
Leg2[#Leg2+1]={}
Leg2[#Leg2]= LLL45
LL44 = piece"LL44"
Leg2[#Leg2+1]={}
Leg2[#Leg2]= LL44
L48 = piece"L48"
Leg2[#Leg2+1]={}
Leg2[#Leg2]= L48
Leg3={}

L53 = piece"L53"
Leg3[#Leg3+1]={}
Leg3[#Leg3]= L53
LL52 = piece"LL52"
Leg3[#Leg3+1]={}
Leg3[#Leg3]= LL52
LLL49 = piece"LLL49"
Leg3[#Leg3+1]={}
Leg3[#Leg3]= LLL49

Leg4={}

LLL56 = piece"LLL56"
Leg4[#Leg4+1]={}
Leg4[#Leg4]= LLL56
LL48 = piece"LL48"
Leg4[#Leg4+1]={}
Leg4[#Leg4]= LL48
L52 = piece"L52"
Leg4[#Leg4+1]={}
Leg4[#Leg4]= L52
Leg5={}

L60 = piece"L60"
Leg5[#Leg5+1]={}
Leg5[#Leg5]= L60
LL57 = piece"LL57"
Leg5[#Leg5+1]={}
Leg5[#Leg5]= LL57
LLL64 = piece"LLL64"
Leg5[#Leg5+1]={}
Leg5[#Leg5]= LLL64
Leg6={}


LLL61 = piece"LLL61"
Leg6[#Leg6+1]={}
Leg6[#Leg6]= LLL61
LL61 = piece"LL61"
Leg6[#Leg6+1]={}
Leg6[#Leg6]= LL61
L61 = piece"L61"
Leg6[#Leg6+1]={}
Leg6[#Leg6]= L61

Arms={}
AL29 = piece"AL29"
Arms[#Arms+1]={}
Arms[#Arms]= AL29
A29 = piece"A29"
Arms[#Arms+1]={}
Arms[#Arms]= A29
AL25 = piece"AL25"
Arms[#Arms+1]={}
Arms[#Arms]= AL25
A26 = piece"A26"
Arms[#Arms+1]={}
Arms[#Arms]= A26


overArmour[1]={arms=Arms, leg1=Leg1,leg2=Leg2,leg3=Leg3,leg4=Leg4,leg5=Leg5,leg6=Leg6}

Leg1={}

L43 = piece"L43"
Leg1[#Leg1+1]={}
Leg1[#Leg1]= L43

LL41 = piece"LL41"
Leg1[#Leg1+1]={}
Leg1[#Leg1]= LL41
LLL42 = piece"LLL42"
Leg1[#Leg1+1]={}
Leg1[#Leg1]= LLL42


Leg2={}
LLL46 = piece"LLL46"
Leg2[#Leg2+1]={}
Leg2[#Leg2]= LLL46
L47 = piece"L47"
Leg2[#Leg2+1]={}
Leg2[#Leg2]= L47
LL45 = piece"LL45"
Leg2[#Leg2+1]={}
Leg2[#Leg2]= LL45

Leg3={}

L54 = piece"L54"
Leg3[#Leg3+1]={}
Leg3[#Leg3]= L54
LL53 = piece"LL53"
Leg3[#Leg3+1]={}
Leg3[#Leg3]= LL53
LLL53 = piece"LLL53"
Leg3[#Leg3+1]={}
Leg3[#Leg3]= LLL53

Leg4={}

L51 = piece"L51"
Leg4[#Leg4+1]={}
Leg4[#Leg4]= L51

LL49 = piece"LL49"
Leg4[#Leg4+1]={}
Leg4[#Leg4]= LL49

LLL52 = piece"LLL52"
Leg4[#Leg4+1]={}
Leg4[#Leg4]= LLL52

Leg5={}
L62 = piece"L62"
Leg5[#Leg5+1]={}
Leg5[#Leg5]= L62
LL58 = piece"LL58"
Leg5[#Leg5+1]={}
Leg5[#Leg5]= LL58
LLL65 = piece"LLL65"
Leg5[#Leg5+1]={}
Leg5[#Leg5]= LLL65

Leg6={}
L59 = piece"L59"
Leg6[#Leg6+1]={}
Leg6[#Leg6]= L59
LL62 = piece"LL62"
Leg6[#Leg6+1]={}
Leg6[#Leg6]= LL62
LLL60 = piece"LLL60"
Leg6[#Leg6+1]={}
Leg6[#Leg6]= LLL60

Arms={}
AL30 = piece"AL30"
Arms[#Arms+1]={}
Arms[#Arms]= AL30
A30 = piece"A30"
Arms[#Arms+1]={}
Arms[#Arms]= A30
AL26 = piece"AL26"
Arms[#Arms+1]={}
Arms[#Arms]= AL26
A27 = piece"A27"
Arms[#Arms+1]={}
Arms[#Arms]= A27


overArmour[2]={arms=Arms, leg1=Leg1,leg2=Leg2,leg3=Leg3,leg4=Leg4,leg5=Leg5,leg6=Leg6}


Leg1={}
L42 = piece"L42"
Leg1[#Leg1+1]={}
Leg1[#Leg1]= L42
LLL43 = piece"LLL43"
Leg1[#Leg1+1]={}
Leg1[#Leg1]= LLL43
LL42 = piece"LL42"
Leg1[#Leg1+1]={}
Leg1[#Leg1]= LL42


Leg2={}


LLL47 = piece"LLL47"
Leg2[#Leg2+1]={}
Leg2[#Leg2]= LLL47
LL46 = piece"LL46"
Leg2[#Leg2+1]={}
Leg2[#Leg2]= LL46
L46 = piece"L46"
Leg2[#Leg2+1]={}
Leg2[#Leg2]= L46

Leg3={}

L55 = piece"L55"
Leg3[#Leg3+1]={}
Leg3[#Leg3]= L55
LLL54 = piece"LLL54"
Leg3[#Leg3+1]={}
Leg3[#Leg3]= LLL54
LL54 = piece"LL54"
Leg3[#Leg3+1]={}
Leg3[#Leg3]= LL54

Leg4={}


LLL51 = piece"LLL51"
Leg4[#Leg4+1]={}
Leg4[#Leg4]= LLL51
LL50 = piece"LL50"
Leg4[#Leg4+1]={}
Leg4[#Leg4]= LL50
L50 = piece"L50"
Leg4[#Leg4+1]={}
Leg4[#Leg4]= L50

Leg5={}

L63 = piece"L63"
Leg5[#Leg5+1]={}
Leg5[#Leg5]= L63
LLL62 = piece"LLL62"
Leg5[#Leg5+1]={}
Leg5[#Leg5]= LLL62
LL59 = piece"LL59"
Leg5[#Leg5+1]={}
Leg5[#Leg5]= LL59
Leg6={}
LLL59 = piece"LLL59"
Leg6[#Leg6+1]={}
Leg6[#Leg6]= LLL59
LL63 = piece"LL63"
Leg6[#Leg6+1]={}
Leg6[#Leg6]= LL63
L58 = piece"L58"
Leg6[#Leg6+1]={}
Leg6[#Leg6]= L58

Arms={}

AL31 = piece"AL31"
Arms[#Arms+1]={}
Arms[#Arms]= AL31
A31 = piece"A31"
Arms[#Arms+1]={}
Arms[#Arms]= A31
AL27 = piece"AL27"
Arms[#Arms+1]={}
Arms[#Arms]= AL27
A28 = piece"A28"
Arms[#Arms+1]={}
Arms[#Arms]= A28


overArmour[3]={arms=Arms, leg1=Leg1,leg2=Leg2,leg3=Leg3,leg4=Leg4,leg5=Leg5,leg6=Leg6}

Leg4={}


shieldb22 = piece"shieldb22"
Leg4[#Leg4+1]={}
Leg4[#Leg4]= shieldb22
shieldb25 = piece"shieldb25"
Leg4[#Leg4+1]={}
Leg4[#Leg4]= shieldb25


Leg3={}


shieldb23 = piece"shieldb23"
Leg3[#Leg3+1]={}
Leg3[#Leg3]= shieldb23

shieldb24 = piece"shieldb24"
Leg3[#Leg3+1]={}
Leg3[#Leg3]= shieldb24

Leg5={}


shieldb27 = piece"shieldb27"
Leg5[#Leg5+1]={}
Leg5[#Leg5]= shieldb27

shieldb28 = piece"shieldb28"
Leg5[#Leg5+1]={}
Leg5[#Leg5]= shieldb28

Leg6={}

shieldb26 = piece"shieldb26"
Leg6[#Leg6+1]={}
Leg6[#Leg6]= shieldb26
shieldb29 = piece"shieldb29"
Leg6[#Leg6+1]={}
Leg6[#Leg6]= shieldb29

Leg1={}
shieldb26 = piece"shieldb26"
Leg1[#Leg1+1]={}
Leg1[#Leg1]= shieldb26
shieldb29 = piece"shieldb29"
Leg1[#Leg1+1]={}
Leg1[#Leg1]= shieldb29

Leg2={}
shieldb18 = piece"shieldb18"
Leg2[#Leg2+1]={}
Leg2[#Leg2]= shieldb18

Leg2[#Leg2+1]={}
Leg2[#Leg2]= piece"shieldb17"

Arms={}

overArmour[4]={arms=Arms, leg1=Leg1,leg2=Leg2,leg3=Leg3,leg4=Leg4,leg5=Leg5,leg6=Leg6}




local piecesTable={}

center = piece"center"
piecesTable[#piecesTable+1]= center
testComEnder3DS = piece"testComEnder.3DS"
piecesTable[#piecesTable+1]= testComEnder3DS
CenterHip = piece"CenterHip"
piecesTable[#piecesTable+1]= CenterHip
LS08 = piece"LS08"
piecesTable[#piecesTable+1]= LS08
L45 = piece"L45"
piecesTable[#piecesTable+1]= L45
LK08 = piece"LK08"
piecesTable[#piecesTable+1]= LK08
LL46 = piece"LL46"
piecesTable[#piecesTable+1]= LL46
LSK08 = piece"LSK08"
piecesTable[#piecesTable+1]= LSK08
LLL48 = piece"LLL48"
piecesTable[#piecesTable+1]= LLL48
LF1 = piece"LF1"
piecesTable[#piecesTable+1]= LF1
cleanFoot1 = piece"cleanFoot1"
piecesTable[#piecesTable+1]= cleanFoot1
dirtyShoe1 = piece"dirtyShoe1"
piecesTable[#piecesTable+1]= dirtyShoe1
shieldb21 = piece"shieldb21"
piecesTable[#piecesTable+1]= shieldb21
shield20 = piece"shield20"
piecesTable[#piecesTable+1]= shield20
shieldb20 = piece"shieldb20"
piecesTable[#piecesTable+1]= shieldb20
shield19 = piece"shield19"
piecesTable[#piecesTable+1]= shield19
LLL47 = piece"LLL47"
piecesTable[#piecesTable+1]= LLL47
LLL46 = piece"LLL46"
piecesTable[#piecesTable+1]= LLL46
LLL45 = piece"LLL45"
piecesTable[#piecesTable+1]= LLL45
LL45 = piece"LL45"
piecesTable[#piecesTable+1]= LL45
LL47 = piece"LL47"
piecesTable[#piecesTable+1]= LL47
L46 = piece"L46"
piecesTable[#piecesTable+1]= L46
L47 = piece"L47"
piecesTable[#piecesTable+1]= L47
L48 = piece"L48"
piecesTable[#piecesTable+1]= L48
TR32 = piece"TR32"
piecesTable[#piecesTable+1]= TR32
TR33 = piece"TR33"
piecesTable[#piecesTable+1]= TR33
TR35 = piece"TR35"
piecesTable[#piecesTable+1]= TR35
TR36 = piece"TR36"
piecesTable[#piecesTable+1]= TR36
TR38 = piece"TR38"
piecesTable[#piecesTable+1]= TR38
LS07 = piece"LS07"
piecesTable[#piecesTable+1]= LS07
L44 = piece"L44"
piecesTable[#piecesTable+1]= L44
L43 = piece"L43"
piecesTable[#piecesTable+1]= L43
L42 = piece"L42"
piecesTable[#piecesTable+1]= L42
L41 = piece"L41"
piecesTable[#piecesTable+1]= L41
LK07 = piece"LK07"
piecesTable[#piecesTable+1]= LK07
LL41 = piece"LL41"
piecesTable[#piecesTable+1]= LL41
LL44 = piece"LL44"
piecesTable[#piecesTable+1]= LL44
LSK07 = piece"LSK07"
piecesTable[#piecesTable+1]= LSK07
LLL41 = piece"LLL41"
piecesTable[#piecesTable+1]= LLL41
LLL42 = piece"LLL42"
piecesTable[#piecesTable+1]= LLL42
LLL43 = piece"LLL43"
piecesTable[#piecesTable+1]= LLL43
LLL44 = piece"LLL44"
piecesTable[#piecesTable+1]= LLL44
shieldb17 = piece"shieldb17"
piecesTable[#piecesTable+1]= shieldb17
shield16 = piece"shield16"
piecesTable[#piecesTable+1]= shield16
LF07 = piece"LF07"
piecesTable[#piecesTable+1]= LF07
cleanFoot0 = piece"cleanFoot0"
piecesTable[#piecesTable+1]= cleanFoot0
dirtyShoe0 = piece"dirtyShoe0"
piecesTable[#piecesTable+1]= dirtyShoe0
shieldb18 = piece"shieldb18"
piecesTable[#piecesTable+1]= shieldb18
shield17 = piece"shield17"
piecesTable[#piecesTable+1]= shield17
LL42 = piece"LL42"
piecesTable[#piecesTable+1]= LL42
LL43 = piece"LL43"
piecesTable[#piecesTable+1]= LL43
ForwardHIP = piece"ForwardHIP"
piecesTable[#piecesTable+1]= ForwardHIP
TR42 = piece"TR42"
piecesTable[#piecesTable+1]= TR42
TR45 = piece"TR45"
piecesTable[#piecesTable+1]= TR45
TR48 = piece"TR48"
piecesTable[#piecesTable+1]= TR48
LS09 = piece"LS09"
piecesTable[#piecesTable+1]= LS09
L53 = piece"L53"
piecesTable[#piecesTable+1]= L53
L54 = piece"L54"
piecesTable[#piecesTable+1]= L54
L55 = piece"L55"
piecesTable[#piecesTable+1]= L55
L56 = piece"L56"
piecesTable[#piecesTable+1]= L56
LK10 = piece"LK10"
piecesTable[#piecesTable+1]= LK10
LL52 = piece"LL52"
piecesTable[#piecesTable+1]= LL52
LL55 = piece"LL55"
piecesTable[#piecesTable+1]= LL55
LSK09 = piece"LSK09"
piecesTable[#piecesTable+1]= LSK09
LLL49 = piece"LLL49"
piecesTable[#piecesTable+1]= LLL49
LLL53 = piece"LLL53"
piecesTable[#piecesTable+1]= LLL53
LLL54 = piece"LLL54"
piecesTable[#piecesTable+1]= LLL54
LLL55 = piece"LLL55"
piecesTable[#piecesTable+1]= LLL55
shieldb23 = piece"shieldb23"
piecesTable[#piecesTable+1]= shieldb23
shield21 = piece"shield21"
piecesTable[#piecesTable+1]= shield21
LF09 = piece"LF09"
piecesTable[#piecesTable+1]= LF09
cleanFoot2 = piece"cleanFoot2"
piecesTable[#piecesTable+1]= cleanFoot2
dirtyShoe2 = piece"dirtyShoe2"
piecesTable[#piecesTable+1]= dirtyShoe2
shieldb24 = piece"shieldb24"
piecesTable[#piecesTable+1]= shieldb24
shield22 = piece"shield22"
piecesTable[#piecesTable+1]= shield22
LL53 = piece"LL53"
piecesTable[#piecesTable+1]= LL53
LL54 = piece"LL54"
piecesTable[#piecesTable+1]= LL54
LS10 = piece"LS10"
piecesTable[#piecesTable+1]= LS10
L49 = piece"L49"
piecesTable[#piecesTable+1]= L49
LK09 = piece"LK09"
piecesTable[#piecesTable+1]= LK09
LL49 = piece"LL49"
piecesTable[#piecesTable+1]= LL49
LL51 = piece"LL51"
piecesTable[#piecesTable+1]= LL51
LSK10 = piece"LSK10"
piecesTable[#piecesTable+1]= LSK10
LLL50 = piece"LLL50"
piecesTable[#piecesTable+1]= LLL50
LF3 = piece"LF3"
piecesTable[#piecesTable+1]= LF3
cleanFoot3 = piece"cleanFoot3"
piecesTable[#piecesTable+1]= cleanFoot3
dirtyShoe3 = piece"dirtyShoe3"
piecesTable[#piecesTable+1]= dirtyShoe3
shieldb22 = piece"shieldb22"
piecesTable[#piecesTable+1]= shieldb22
shield23 = piece"shield23"
piecesTable[#piecesTable+1]= shield23
shieldb25 = piece"shieldb25"
piecesTable[#piecesTable+1]= shieldb25
shield24 = piece"shield24"
piecesTable[#piecesTable+1]= shield24
LLL51 = piece"LLL51"
piecesTable[#piecesTable+1]= LLL51
LLL52 = piece"LLL52"
piecesTable[#piecesTable+1]= LLL52
LLL56 = piece"LLL56"
piecesTable[#piecesTable+1]= LLL56
LL48 = piece"LL48"
piecesTable[#piecesTable+1]= LL48
LL50 = piece"LL50"
piecesTable[#piecesTable+1]= LL50
L50 = piece"L50"
piecesTable[#piecesTable+1]= L50
L51 = piece"L51"
piecesTable[#piecesTable+1]= L51
L52 = piece"L52"
piecesTable[#piecesTable+1]= L52
TRBACK = piece"TRBACK"
piecesTable[#piecesTable+1]= TRBACK
fspine03 = piece"fspine03"
piecesTable[#piecesTable+1]= fspine03
bpine02 = piece"bpine02"
piecesTable[#piecesTable+1]= bpine02
TR52 = piece"TR52"
piecesTable[#piecesTable+1]= TR52
TR55 = piece"TR55"
piecesTable[#piecesTable+1]= TR55
TR56 = piece"TR56"
piecesTable[#piecesTable+1]= TR56
TR57 = piece"TR57"
piecesTable[#piecesTable+1]= TR57
TR58 = piece"TR58"
piecesTable[#piecesTable+1]= TR58
LS11 = piece"LS11"
piecesTable[#piecesTable+1]= LS11
L61 = piece"L61"
piecesTable[#piecesTable+1]= L61
L62 = piece"L62"
piecesTable[#piecesTable+1]= L62
L63 = piece"L63"
piecesTable[#piecesTable+1]= L63
L64 = piece"L64"
piecesTable[#piecesTable+1]= L64
LK11 = piece"LK11"
piecesTable[#piecesTable+1]= LK11
LL57 = piece"LL57"
piecesTable[#piecesTable+1]= LL57
LL60 = piece"LL60"
piecesTable[#piecesTable+1]= LL60
LSK11 = piece"LSK11"
piecesTable[#piecesTable+1]= LSK11
LLL64 = piece"LLL64"
piecesTable[#piecesTable+1]= LLL64
LLL65 = piece"LLL65"
piecesTable[#piecesTable+1]= LLL65
LLL62 = piece"LLL62"
piecesTable[#piecesTable+1]= LLL62
LLL63 = piece"LLL63"
piecesTable[#piecesTable+1]= LLL63
shieldb27 = piece"shieldb27"
piecesTable[#piecesTable+1]= shieldb27
shield25 = piece"shield25"
piecesTable[#piecesTable+1]= shield25
LF11 = piece"LF11"
piecesTable[#piecesTable+1]= LF11
cleanFoot4 = piece"cleanFoot4"
piecesTable[#piecesTable+1]= cleanFoot4
dirtyShoe4 = piece"dirtyShoe4"
piecesTable[#piecesTable+1]= dirtyShoe4
shieldb28 = piece"shieldb28"
piecesTable[#piecesTable+1]= shieldb28
shield26 = piece"shield26"
piecesTable[#piecesTable+1]= shield26
LL58 = piece"LL58"
piecesTable[#piecesTable+1]= LL58
LL59 = piece"LL59"
piecesTable[#piecesTable+1]= LL59
LS12 = piece"LS12"
piecesTable[#piecesTable+1]= LS12
L57 = piece"L57"
piecesTable[#piecesTable+1]= L57
LK12 = piece"LK12"
piecesTable[#piecesTable+1]= LK12
LL62 = piece"LL62"
piecesTable[#piecesTable+1]= LL62
LL64 = piece"LL64"
piecesTable[#piecesTable+1]= LL64
LSK12 = piece"LSK12"
piecesTable[#piecesTable+1]= LSK12
LLL58 = piece"LLL58"
piecesTable[#piecesTable+1]= LLL58
LF12 = piece"LF12"
piecesTable[#piecesTable+1]= LF12
cleanFoot5 = piece"cleanFoot5"
piecesTable[#piecesTable+1]= cleanFoot5
dirtyShoe5 = piece"dirtyShoe5"
piecesTable[#piecesTable+1]= dirtyShoe5
shieldb26 = piece"shieldb26"
piecesTable[#piecesTable+1]= shieldb26
shield27 = piece"shield27"
piecesTable[#piecesTable+1]= shield27
shieldb29 = piece"shieldb29"
piecesTable[#piecesTable+1]= shieldb29
shield28 = piece"shield28"
piecesTable[#piecesTable+1]= shield28
LLL59 = piece"LLL59"
piecesTable[#piecesTable+1]= LLL59
LLL60 = piece"LLL60"
piecesTable[#piecesTable+1]= LLL60
LLL61 = piece"LLL61"
piecesTable[#piecesTable+1]= LLL61
LL61 = piece"LL61"
piecesTable[#piecesTable+1]= LL61
LL63 = piece"LL63"
piecesTable[#piecesTable+1]= LL63
L58 = piece"L58"
piecesTable[#piecesTable+1]= L58
L59 = piece"L59"
piecesTable[#piecesTable+1]= L59
L60 = piece"L60"
piecesTable[#piecesTable+1]= L60
spinMe = piece"spinMe"
piecesTable[#piecesTable+1]= spinMe
glaunch = piece"glaunch"
piecesTable[#piecesTable+1]= glaunch
mag1 = piece"mag1"
piecesTable[#piecesTable+1]= mag1
gr1 = piece"gr1"
piecesTable[#piecesTable+1]= gr1
gr2 = piece"gr2"
piecesTable[#piecesTable+1]= gr2
gr3 = piece"gr3"
piecesTable[#piecesTable+1]= gr3
gr4 = piece"gr4"
piecesTable[#piecesTable+1]= gr4
mag2 = piece"mag2"
piecesTable[#piecesTable+1]= mag2
mag3 = piece"mag3"
piecesTable[#piecesTable+1]= mag3
gGrenade = piece"gGrenade"
piecesTable[#piecesTable+1]= gGrenade
bb05 = piece"bb05"
piecesTable[#piecesTable+1]= bb05
bb06 = piece"bb06"
piecesTable[#piecesTable+1]= bb06
bb07 = piece"bb07"
piecesTable[#piecesTable+1]= bb07
bb08 = piece"bb08"
piecesTable[#piecesTable+1]= bb08
HA08 = piece"HA08"
piecesTable[#piecesTable+1]= HA08
AmmoFlareGunTurret = piece"AmmoFlareGunTurret"
piecesTable[#piecesTable+1]= AmmoFlareGunTurret
EYE01 = piece"EYE01"
piecesTable[#piecesTable+1]= EYE01
HA05 = piece"HA05"
piecesTable[#piecesTable+1]= HA05
HA06 = piece"HA06"
piecesTable[#piecesTable+1]= HA06
HA07 = piece"HA07"
piecesTable[#piecesTable+1]= HA07
HA09 = piece"HA09"
piecesTable[#piecesTable+1]= HA09
sniper = piece"sniper"
piecesTable[#piecesTable+1]= sniper
ARML = piece"ARML"
piecesTable[#piecesTable+1]= ARML
A32 = piece"A32"
piecesTable[#piecesTable+1]= A32
AS04 = piece"AS04"
piecesTable[#piecesTable+1]= AS04
AL29 = piece"AL29"
piecesTable[#piecesTable+1]= AL29
AL30 = piece"AL30"
piecesTable[#piecesTable+1]= AL30
AL31 = piece"AL31"
piecesTable[#piecesTable+1]= AL31
AL32 = piece"AL32"
piecesTable[#piecesTable+1]= AL32
SMG04 = piece"SMG04"
piecesTable[#piecesTable+1]= SMG04
SMG1B03 = piece"SMG1B03"
piecesTable[#piecesTable+1]= SMG1B03
SMG_EMIT1 = piece"SMG_EMIT1"
piecesTable[#piecesTable+1]= SMG_EMIT1
SMG1B04 = piece"SMG1B04"
piecesTable[#piecesTable+1]= SMG1B04
SMG_EMIT2 = piece"SMG_EMIT2"
piecesTable[#piecesTable+1]= SMG_EMIT2
A29 = piece"A29"
piecesTable[#piecesTable+1]= A29
A30 = piece"A30"
piecesTable[#piecesTable+1]= A30
A31 = piece"A31"
piecesTable[#piecesTable+1]= A31
ARMR = piece"ARMR"
piecesTable[#piecesTable+1]= ARMR
A25 = piece"A25"
piecesTable[#piecesTable+1]= A25
AS03 = piece"AS03"
piecesTable[#piecesTable+1]= AS03
AL25 = piece"AL25"
piecesTable[#piecesTable+1]= AL25
AL26 = piece"AL26"
piecesTable[#piecesTable+1]= AL26
AL27 = piece"AL27"
piecesTable[#piecesTable+1]= AL27
AL28 = piece"AL28"
piecesTable[#piecesTable+1]= AL28
SMG03 = piece"SMG03"
piecesTable[#piecesTable+1]= SMG03
SMG2B03 = piece"SMG2B03"
piecesTable[#piecesTable+1]= SMG2B03
SMG_EMIT4 = piece"SMG_EMIT4"
piecesTable[#piecesTable+1]= SMG_EMIT4
SMG2B04 = piece"SMG2B04"
piecesTable[#piecesTable+1]= SMG2B04
SMG_EMIT3 = piece"SMG_EMIT3"
piecesTable[#piecesTable+1]= SMG_EMIT3
SunBurst2 = piece"SunBurst2"
piecesTable[#piecesTable+1]= SunBurst2
SunBurst3 = piece"SunBurst3"
piecesTable[#piecesTable+1]= SunBurst3
piecesTable[#piecesTable+1]= RazorFactory
RazorFactory = piece"RazorFactory"
RazorDroneFactory={RazorFactory}

MagneticSh = piece"MagneticSh"
piecesTable[#piecesTable+1]= MagneticSh
spear = piece"spear"
piecesTable[#piecesTable+1]= spear
ShotArm02 = piece"ShotArm02"
piecesTable[#piecesTable+1]= ShotArm02
ShotArm03 = piece"ShotArm03"
piecesTable[#piecesTable+1]= ShotArm03
ShotArm05 = piece"ShotArm05"
piecesTable[#piecesTable+1]= ShotArm05
ShotArm07 = piece"ShotArm07"
piecesTable[#piecesTable+1]= ShotArm07
ShotArm09 = piece"ShotArm09"
piecesTable[#piecesTable+1]= ShotArm09
shotgunEmit2 = piece"shotgunEmit2"
piecesTable[#piecesTable+1]= shotgunEmit2
shotgunEmit1 = piece"shotgunEmit1"
piecesTable[#piecesTable+1]= shotgunEmit1
shotgunEmit3 = piece"shotgunEmit3"
piecesTable[#piecesTable+1]= shotgunEmit3
bullets = piece"bullets"
piecesTable[#piecesTable+1]= bullets


cMagneto={MagneticSh,
spear       ,
ShotArm02   ,
ShotArm03   ,
ShotArm05   ,
ShotArm07   ,
ShotArm09   ,
shotgunEmit2,
shotgunEmit1,
shotgunEmit3
}


SunBurstTable={}


SunBurst1 = piece"SunBurst1"
piecesTable[#piecesTable+1]= SunBurst1
table.insert(SunBurstTable,SunBurst1)
table.insert(SunBurstTable,SunBurst2)
table.insert(SunBurstTable,SunBurst3)

A26 = piece"A26"
piecesTable[#piecesTable+1]= A26
A27 = piece"A27"
piecesTable[#piecesTable+1]= A27
A28 = piece"A28"
piecesTable[#piecesTable+1]= A28
You = piece"You"
piecesTable[#piecesTable+1]= You

bpine02 = piece"bpine02"
piecesTable[#piecesTable+1]= bpine02	
fspine03 = piece"fspine03"
piecesTable[#piecesTable+1]= fspine03
shieldb19 = piece"shieldb19"
piecesTable[#piecesTable+1]= shieldb19
shield18 = piece"shield18"
piecesTable[#piecesTable+1]= shield18
shieldb16 = piece"shieldb16"
piecesTable[#piecesTable+1]= shieldb16
shield15 = piece"shield15"
piecesTable[#piecesTable+1]= shield15
fspine04 = piece"fspine04"
piecesTable[#piecesTable+1]= fspine04
fspine05 = piece"fspine05"
piecesTable[#piecesTable+1]= fspine05
ArmourTable={}
ArmourTable[#ArmourTable+1]=HA07
ArmourTable[#ArmourTable+1]=HA06
ArmourTable[#ArmourTable+1]=HA09
ArmourTable[#ArmourTable+1]=HA05



Bolt = piece"Bolt"
piecesTable[#piecesTable+1]= Bolt	
Case = piece"Case"
piecesTable[#piecesTable+1]= Case
pin = piece"pin"
piecesTable[#piecesTable+1]= pin
drum = piece"drum"
piecesTable[#piecesTable+1]= drum



guidedMissile=makeTableOfPieceNames("guided",3,1)
for i=1,#guidedMissile do guidedMissile[i]=piece(guidedMissile[i])end

unguidedMissile=makeTableOfPieceNames("unguided",3,1)
for i=1,#unguidedMissile do unguidedMissile[i]=piece(unguidedMissile[i])end

TangleGun=piece"TangleGun"
TangleRota=piece"TangleRota"
TangleBase=piece"TangleBase"
tangleGunT={}

tangleGunT[#tangleGunT+1]=TangleGun
tangleGunT[#tangleGunT+1]=TangleBase
tangleGunT[#tangleGunT+1]=TangleRota



cSniper={}
cSniper[#cSniper+1]={}
cSniper[#cSniper]=sniper
cSniper[#cSniper+1]={}
cSniper[#cSniper]=drum
cSniper[#cSniper+1]={}
cSniper[#cSniper]=Bolt
cSniper[#cSniper+1]={}
cSniper[#cSniper]=pin
cSniper[#cSniper+1]={}
cSniper[#cSniper]=Case


sniperAmmoTable={}
sniperAmmoIterator=1
for i=1,12, 1 do
	name="Ammo0"..i
	x = piece(name)
	piecesTable[#piecesTable+1]= x
	sniperAmmoTable[#sniperAmmoTable+1]=x
end

FlareGun={}
FlareGun[#FlareGun+1]= AmmoFlareGunTurret

fieldscooper = piece"fieldscooper"
piecesTable[#piecesTable+1]= fieldscooper

cFieldScooper={} 
cFieldScooper[#cFieldScooper+1]=fieldscooper
projector1=piece"projector1"
projector2=piece"projector2"
projector3=piece"projector3"
cFieldScooper[#cFieldScooper+1]=projector1
cFieldScooper[#cFieldScooper+1]=projector2
cFieldScooper[#cFieldScooper+1]=projector3

LegsTable={}
for i=8,12, 1 do
	x=i
	if x < 10 then x="0"..x end
	name= "LS"..x
	temp_O_Rary = piece(name)	
	LegsTable[#LegsTable+1]={}
	LegsTable[#LegsTable]=temp_O_Rary
end

BaseArmor = {}
BaseArmor[1] = piece"HA07"
BaseArmor[2] = piece"HA06"
BaseArmor[3] = piece"HA09"
BaseArmor[4] = piece"HA05"


--</PIECES>


basics={}
----[[
basics[#basics+1]=HA08
basics[#basics+1]=bb05
basics[#basics+1]=bb06
basics[#basics+1]=bb07
basics[#basics+1]=bb08

basics[#basics+1]=ARML
basics[#basics+1]=A32
basics[#basics+1]=A28
basics[#basics+1]=You
basics[#basics+1]=AS04
basics[#basics+1]=AS03
basics[#basics+1]=AL32
basics[#basics+1]=AL28
basics[#basics+1]=SMG04
basics[#basics+1]=SMG03


basics[#basics+1]=ARMR

basics[#basics+1]=SMG2B03
basics[#basics+1]=SMG2B04
basics[#basics+1]=SMG1B03
basics[#basics+1]=SMG1B04
basics[#basics+1]=EYE01
basics[#basics+1]=LS08
--TODOx
basics[#basics+1]=CenterHip
basics[#basics+1]=LS07

basics[#basics+1]=LSK08
basics[#basics+1]=LSK07

basics[#basics+1]=L41
basics[#basics+1]=L45



basics[#basics+1]=LK07
basics[#basics+1]=LK08

basics[#basics+1]=LLL46
basics[#basics+1]=LLL44


basics[#basics+1]=LL44
basics[#basics+1]=LF1
basics[#basics+1]=LF07
basics[#basics+1]=cleanFoot0
basics[#basics+1]=cleanFoot1
basicsStart=#basics
basics[#basics+1]=TR32
basics[#basics+1]=TR33
basics[#basics+1]=TR34
basics[#basics+1]=TR35
basics[#basics+1]=TR36
basics[#basics+1]=TR38
SliceGun={}

gLauncher={}
gLauncher[#gLauncher+1]=bpine02
gLauncher[#gLauncher+1]=fspine03
gLauncher[#gLauncher+1]=TRBACK
gLauncher[#gLauncher+1]=spinMe
gLauncher[#gLauncher+1]=glaunch
gLauncher[#gLauncher+1]=gr1
gLauncher[#gLauncher+1]=gr2
gLauncher[#gLauncher+1]=gr3
gLauncher[#gLauncher+1]=gr4
gLauncher[#gLauncher+1]=mag1
gLauncher[#gLauncher+1]=mag2
gLauncher[#gLauncher+1]=mag3

smg={}
smg[#smg+1]=SMG04
smg[#smg+1]=SMG03
smg[#smg+1]=SMG2B03
smg[#smg+1]=SMG2B04
smg[#smg+1]=SMG1B03
smg[#smg+1]=SMG1B04

Eater={}
Eater[#Eater+1]=SunBurst1
Eater[#Eater+1]=SunBurst2
Eater[#Eater+1]=SunBurst3
allWeaponsPieces={cMagneto, RazorDroneFactory, SunBurstTable, cSniper , Eater ,SliceGun, gLauncher ,tangleGunT, unguidedMissile, guidedMissile,FlareGun,cFieldScooper }

--/changed

--]]

local spec=VFS.Include("gamedata/comender.lua")
local rank={}
for _,entry in ipairs(spec.list) do rank[entry.key]=entry.start end
local boolWalking=false
local walkSpeed=1
local SIG_SMG=32
local gSniperHeading,gSniperPitch=0,0
local AmmoFac=piece"AmmoFac"
local shields={}
for i=16,28 do shields[#shields+1]=piece("shield"..i) end

function alwaysWatching()
	local lrand=math.random
	while true do
		x=lrand(-80,-60)
		Turn(EYE01,y_axis,math.rad(x),2.8)
		WaitForTurn(EYE01,y_axis)
		focus=lrand(0,2)
		if focus==1 then 
			for i=1, math.ceil(lrand(4,10)), 1 do
				xadd=lrand(5,10)
				Turn(EYE01,y_axis,math.rad(x+xadd/i),2.8/(i+i))
				Turn(EYE01,x_axis,math.rad(5/i),0.8)
				
				WaitForTurn(EYE01,y_axis)
				Turn(EYE01,y_axis,math.rad(x-xadd/i),2.8/(i+i))
				Turn(EYE01,x_axis,math.rad(-5/i),0.8)
				WaitForTurn(EYE01,y_axis)
			end
		end
		if lrand(0,2)==1 then
			rest=math.ceil(lrand(500,1500))
			Sleep(rest)
		end
		if math.random(0,3)== 1 then
			Turn(EYE01,x_axis,gSniperHeading,0.8)
			Turn(EYE01,y_axis,-gSniperPitch,0.8)
			Sleep(3000)
		end
		x=lrand(60,80)
		Turn(EYE01,y_axis,math.rad(x),2.8)
		WaitForTurn(EYE01,y_axis)
		focus=lrand(0,3)
		if focus==1 then 
			for i=1, math.ceil(lrand(4,10)), 1 do
				xadd=lrand(5,10)
				Turn(EYE01,y_axis,math.rad(x+xadd/i),2.8/(i+i))
				Turn(EYE01,x_axis,math.rad(5/i),0.8)
				
				WaitForTurn(EYE01,y_axis)
				Turn(EYE01,y_axis,math.rad(x-xadd/i),2.8/(i+i))
				Turn(EYE01,x_axis,math.rad(-5/i),0.8)
				WaitForTurn(EYE01,y_axis)
			end
		end
		
		if lrand(0,2)==1 then
			rest=math.ceil(lrand(500,1500))
			Sleep(rest)
		end
		
	end
	
end

function script.StartBuilding(heading, pitch)
	
	--identify Unit
	SetUnitValue(COB.INBUILDSTANCE, 1)
end

Spring.SetUnitNanoPieces(unitID,{ center})

function T(piecename,radx,spx,rady,spy,radz,spz)
	
	if radx ~= nil then
		Turn(piecename,x_axis,math.rad(radx),spx)
	end
	if rady ~= nil then
		Turn(piecename,y_axis,math.rad(rady),spy)
	end
	if radz ~= nil then
		Turn(piecename,z_axis,math.rad(radz),spz)
	end
	
	
end

--variance has to be a positive value at all times 
function DT(piecename,piecename2,radx,spx,rady,spy,variance)
	
	if radx ~= nil then
		var=math.random(-1*variance,variance)
		Turn(piecename,x_axis,math.rad(radx+var),spx)
		var=math.random(-1*variance,variance)
		Turn(piecename2,x_axis,math.rad(radx+var),spx)
	end
	if rady ~= nil then
		Turn(piecename,y_axis,math.rad(rady),spy)
		
		Turn(piecename2,y_axis,math.rad(rady*-1),spy)
	end
	
	
	
end
--http://answers.springlobby.info/questions/427/howto-spinning-wheels-on-moving-units

function walkTheDog()
	
	local lT = T
	local lDT=DT
	local llegs_down=legs_down
	local lLegBoolean=false
	spPlaySoundFile("sounds/cComEnder/startup.wav")
	globalHipTurn=0
	while(true)do 
		Sleep(70)
		while boolWalking==true do
			local lwalkSpeed=walkSpeed
			
			Turn(testComEnder3DS,y_axis,math.rad(0),0.05)
			--	spPlaySoundFile("sounds/cComEnder/comEnderStep.wav")
			--<!LEG>
			Turn(bb05,x_axis,math.rad(3),0.15)
			
			--Turn(ARML,x_axis,math.rad(-3),0.16)
			--Turn(ARMR,x_axis,math.rad(-3),0.16)
			--<!LEG>
			Move(LS10,z_axis,0,walkSpeed)
			Move(LS09,z_axis,0,walkSpeed)
			lDT(LS10,LS09,15,1.7*lwalkSpeed,0,walkSpeed,12)			------------------------------------------
			lDT(LSK10,LSK09,-15,1.7*lwalkSpeed,nil,nil,5)			------------------------------------------
			lDT(LK10,LK09,0,1.7*lwalkSpeed,nil,nil,2)			------------------------------------------
			lDT(LF3,LF09,0,1.7*lwalkSpeed,nil,nil,0)			------------------------------------------
			
			--<BHLEG>
			if lLegBoolean==false then	
				
				lT(LS12,-15,1.7*lwalkSpeed,nil,nil,nil,nil)-- added -
				lT(LSK12,-15,1.7*lwalkSpeed,nil,nil,nil,nil)
				lT(LF12,0,1.7*lwalkSpeed,0,lwalkSpeed,0,lwalkSpeed)
				lT(LK12,0,1.7*lwalkSpeed,0,lwalkSpeed,0,walkSpeed)
				
				lT(LK11,-10,1.7*lwalkSpeed,nil,nil,nil,nil)
				lT(LSK11,0,1.7*lwalkSpeed,nil,nil,nil,nil)
				lT(LF11,0,1.7*lwalkSpeed,0,lwalkSpeed,0,lwalkSpeed)
				lT(LS11,35,2.7*lwalkSpeed,nil,nil,nil,nil)
			else
				lT(LS11,-15,1.7*lwalkSpeed,nil,nil,nil,nil)
				lT(LSK11,-15,1.7*lwalkSpeed,nil,nil,nil,nil)
				lT(LF11,0,1.7*lwalkSpeed,0,lwalkSpeed,0,lwalkSpeed)
				lT(LK11,0,1.7*lwalkSpeed,0,lwalkSpeed,0,walkSpeed)
				
				lT(LK12,-10,1.7*lwalkSpeed,nil,nil,nil,nil)
				lT(LSK12,0,1.7*lwalkSpeed,nil,nil,nil,nil)
				lT(LF12,0,1.7*lwalkSpeed,0,lwalkSpeed,0,lwalkSpeed)
				lT(LS12,35,2.7*lwalkSpeed,nil,nil,nil,nil)
			end
			--</BHLEG>		
			
			------echo("Ccomender::1")
			lT(LS08,-27,1.7*lwalkSpeed,nil,nil,nil,nil)
			lT(LK08,-2,lwalkSpeed,nil,nil,nil,nil)
			lT(LSK08,-21,1.3*lwalkSpeed,nil,nil,nil,nil)
			lT(LF1,49,2.1*walkSpeed,nil,nil,nil,nil)
			------echo("Ccomender::2")
			
			lT(LS07,26,1.4*lwalkSpeed,nil,nil,nil,nil)
			lT(LK07,-9,1.7*lwalkSpeed,nil,nil,nil,nil)
			------echo("Ccomender::2a")
			lT(LSK07,-49,2.2*lwalkSpeed,nil,nil,nil,nil)
			lT(LF07,29,2.1*lwalkSpeed,nil,nil,nil,nil)
			------echo("Ccomender::2b")
			--<WAIT>
			Sleep(500)
			EmitSfx(LF1,1025)
			spPlaySoundFile("sounds/cComEnder/comEnderStep.wav",0.9)	
			lT(LS08,-5,2*lwalkSpeed,nil,nil,nil,nil)
			lT(LK08,-27,3.6*lwalkSpeed,nil,nil,nil,nil)
			------echo("Ccomender::2c")
			lT(LSK08,-19,4*lwalkSpeed,nil,nil,nil,nil)
			lT(LF1,49,8.2*lwalkSpeed,nil,nil,nil,nil)
			------echo("Ccomender::2d")
			lT(LS07,60, 2.1*lwalkSpeed,nil,nil,nil,nil)
			lT(LK07,-9, 1.7*lwalkSpeed,nil,nil,nil,nil)
			------echo("Ccomender::2e")
			lT(LSK07,-49, 2.1* lwalkSpeed,nil,nil,nil,nil)
			lT(LF07,-5, 2.1*lwalkSpeed,nil,nil,nil,nil)
			
			
			lDT(LS10,LS09,45,1.7*lwalkSpeed,nil,nil,6)			------------------------------------------
			lDT(LSK10,LSK09,-65,1.7*lwalkSpeed,nil,nil,5)			------------------------------------------
			lDT(LK10,LK09,-15,1.7*lwalkSpeed,nil,nil,2)			------------------------------------------
			lDT(LF3,LF09,35,1.7*lwalkSpeed,nil,nil,2)			------------------------------------------
			
			--<BHLEG>
			if lLegBoolean== false then	
				lT(LS12,-45,1.7*lwalkSpeed,nil,nil,nil,nil)
				lT(LSK12,5,1.7*lwalkSpeed,nil,nil,nil,nil)
				lT(LF12,35,1.7*lwalkSpeed,0,lwalkSpeed,0,lwalkSpeed)
				lT(LK12,15,1.7*lwalkSpeed,0,lwalkSpeed,0,walkSpeed)
				
				lT(LS11,55,2.7*lwalkSpeed,nil,nil,nil,nil)
				lT(LK11,-10,1.7*lwalkSpeed,nil,nil,nil,nil)
				lT(LSK11,-28,1.7*lwalkSpeed,nil,nil,nil,nil)
				lT(LF11,-15,1.7*lwalkSpeed,0,lwalkSpeed,0,lwalkSpeed)
			else
				lT(LS11,-45,1.7*lwalkSpeed,nil,nil,nil,nil)
				lT(LSK11,5,1.7*lwalkSpeed,nil,nil,nil,nil)
				lT(LF11,35,1.7*lwalkSpeed,0,lwalkSpeed,0,lwalkSpeed)
				lT(LK11,15,1.7*lwalkSpeed,0,lwalkSpeed,0,walkSpeed)
				
				lT(LS12,55,2.7*lwalkSpeed,nil,nil,nil,nil)
				lT(LK12,-10,1.7*lwalkSpeed,nil,nil,nil,nil)
				lT(LSK12,-28,1.7*lwalkSpeed,nil,nil,nil,nil)
				lT(LF12,-15,1.7*lwalkSpeed,0,lwalkSpeed,0,lwalkSpeed)
			end
			
			--</BHLEG>		
			--<WAIT>
			------echo("Ccomender::3")
			Sleep(300)
			lT(LS08,26,1.7*lwalkSpeed,nil,nil,nil,nil)
			lT(LK08,-9,1.7*lwalkSpeed,nil,nil,nil,nil)
			lT(LSK08,-49,2.2* lwalkSpeed,nil,nil,nil,nil)
			lT(LF1,29,2.1*lwalkSpeed,nil,nil,nil,nil)
			
			lT(LS07,-2,3.2*lwalkSpeed,nil,nil,nil,nil)
			lT(LK07,4,1.7*lwalkSpeed,nil,nil,nil,nil)
			lT(LSK07,-58,2.2*lwalkSpeed,nil,nil,nil,nil)
			lT(LF07,59,3.2*lwalkSpeed,nil,nil,nil,nil)
			--<WAIT>
			--<BHLEG>
			if lLegBoolean==false then
				lT(LS12,-25,1.7*lwalkSpeed,nil,nil,nil,nil)
				lT(LSK12,35,1.7*lwalkSpeed,nil,nil,nil,nil)
				lT(LF12,25,1.7*lwalkSpeed,0,lwalkSpeed,0,lwalkSpeed)
				lT(LK12,-35,1.7*lwalkSpeed,0,lwalkSpeed,0,walkSpeed)
				
				lT(LS11,110,2.7*lwalkSpeed,nil,nil,nil,nil)
				lT(LK11,-90,2.7*lwalkSpeed,nil,nil,nil,nil)
				lT(LSK11,30,1.7*lwalkSpeed,nil,nil,nil,nil)
				lT(LF11,-45,1.7*lwalkSpeed,0,lwalkSpeed,0,lwalkSpeed)
			else
				lT(LS11,-25,1.7*lwalkSpeed,nil,nil,nil,nil)
				lT(LSK11,35,1.7*lwalkSpeed,nil,nil,nil,nil)
				lT(LF11,25,1.7*lwalkSpeed,0,lwalkSpeed,0,lwalkSpeed)
				lT(LK11,-35,1.7*lwalkSpeed,0,lwalkSpeed,0,walkSpeed)
				
				lT(LS12,110,2.7*lwalkSpeed,nil,nil,nil,nil)
				lT(LK12,-90,2.7*lwalkSpeed,nil,nil,nil,nil)
				lT(LSK12,30,1.7*lwalkSpeed,nil,nil,nil,nil)
				lT(LF12,-45,1.7*lwalkSpeed,0,lwalkSpeed,0,lwalkSpeed)
			end
			--</BHLEG>		
			
			lDT(LS10,LS09,65,2.7*lwalkSpeed,nil,nil,6)			------------------------------------------
			lDT(LSK10,LSK09,-71,1.7*lwalkSpeed,nil,nil,5)			------------------------------------------
			lDT(LK10,LK09,-25,1.7*lwalkSpeed,nil,nil,2)			------------------------------------------
			lDT(LF3,LF09,29,2.7*lwalkSpeed,nil,nil,1)			------------------------------------------
			
			------echo("Ccomender::4")
			Sleep(400)
			--<!LEG>		
			Turn(bb05,x_axis,math.rad(-1),0.15)
			--Turn(ARMR,x_axis,math.rad(1),0.16)
			--Turn(ARML,x_axis,math.rad(1),0.16)
			
			
			--<!LEG>
			lT(LS08,60, 2.1*lwalkSpeed,nil,nil,nil,nil)
			lT(LK08,-9, 1.7*lwalkSpeed,nil,nil,nil,nil)
			lT(LSK08,-49, 2.2*lwalkSpeed,nil,nil,nil,nil)
			lT(LF1,-5,2.1*lwalkSpeed,nil,nil,nil,nil)
			
			lT(LS07,-27,2.2*lwalkSpeed,nil,nil,nil,nil)
			lT(LK07,-2,lwalkSpeed,nil,nil,nil,nil)
			lT(LSK07,-21,2.2*lwalkSpeed,nil,nil,nil,nil)
			lT(LF07,49,4.2*lwalkSpeed,nil,nil,nil,nil)
			
			--<BHLEG>
			if lLegBoolean==false then
				lT(LS12,-15,1.7*lwalkSpeed,nil,nil,nil,nil)
				lT(LSK12,0,1.7*lwalkSpeed,nil,nil,nil,nil)
				lT(LF12,35,1.7*lwalkSpeed,0,lwalkSpeed,0,lwalkSpeed)
				lT(LK12,-15,1.7*lwalkSpeed,0,lwalkSpeed,0,walkSpeed)
				
				lT(LS11,35,2.7*lwalkSpeed,nil,nil,nil,nil)
				lT(LK11,15,2.7*lwalkSpeed,nil,nil,nil,nil)
				lT(LSK11,35,1.7*lwalkSpeed,nil,nil,nil,nil)
				lT(LF11,-36,1.7*lwalkSpeed,0,lwalkSpeed,0,lwalkSpeed)
			else
				lT(LS11,-15,1.7*lwalkSpeed,nil,nil,nil,nil)
				lT(LSK11,0,1.7*lwalkSpeed,nil,nil,nil,nil)
				lT(LF11,35,1.7*lwalkSpeed,0,lwalkSpeed,0,lwalkSpeed)
				lT(LK11,-15,1.7*lwalkSpeed,0,lwalkSpeed,0,walkSpeed)
				
				lT(LS12,35,2.7*lwalkSpeed,nil,nil,nil,nil)
				lT(LK12,15,2.7*lwalkSpeed,nil,nil,nil,nil)
				lT(LSK12,35,1.7*lwalkSpeed,nil,nil,nil,nil)
				lT(LF12,-36,1.7*lwalkSpeed,0,lwalkSpeed,0,lwalkSpeed)
			end
			--</BHLEG>		
			
			lDT(LS10,LS09,115,2.7*lwalkSpeed,-18,walkSpeed,6)	
			Move(LS10,z_axis,-1,walkSpeed)
			Move(LS09,z_axis,-1,walkSpeed)
			
			lDT(LSK10,LSK09,-12,1.7*lwalkSpeed,nil,nil,5)			------------------------------------------
			lDT(LK10,LK09,-80,1.7*lwalkSpeed,nil,nil,2)			------------------------------------------
			lDT(LF3,LF09,-38,2.7*lwalkSpeed,nil,nil,1)			------------------------------------------
			
			
			--<WAIT>
			------echo("Ccomender::5")
			
			Sleep(500)
			EmitSfx(LF09,1025)
			spPlaySoundFile("sounds/cComEnder/comEnderStep.wav",0.9)	
			lT(LS08,-2,3.2*lwalkSpeed,nil,nil,nil,nil)
			lT(LK08,4,1.7*lwalkSpeed,nil,nil,nil,nil)
			lT(LSK08,-58,2.2*lwalkSpeed,nil,nil,nil,nil)
			lT(LF1,59,3.2*lwalkSpeed,nil,nil,nil,nil)
			
			lT(LS07,-5,2.2*lwalkSpeed,nil,nil,nil,nil)
			lT(LK07,-27,lwalkSpeed,nil,nil,nil,nil)
			lT(LSK07,-19,2.0*lwalkSpeed,nil,nil,nil,nil)
			lT(LF07,49,4.2*lwalkSpeed,nil,nil,nil,nil)
			--<WAIT>
			------echo("Ccomender::6")
			--<BHLEG>
			if lLegBoolean==false then
				lT(LS12,0,1.7*lwalkSpeed,nil,nil,nil,nil)
				lT(LSK12,0,1.7*lwalkSpeed,nil,nil,nil,nil)
				lT(LF12,0,1.7*lwalkSpeed,0,lwalkSpeed,0,lwalkSpeed)
				lT(LK12,0,1.7*lwalkSpeed,0,lwalkSpeed,0,walkSpeed)
				
				lT(LS11,0,2.7*lwalkSpeed,nil,nil,nil,nil)
				lT(LK11,-15,2.7*lwalkSpeed,nil,nil,nil,nil)
				lT(LSK11,86,2.7*lwalkSpeed,nil,nil,nil,nil)
				lT(LF11,16,1.7*lwalkSpeed,0,lwalkSpeed,0,lwalkSpeed)
				lLegBoolean=true
			else
				lT(LS11,0,1.7*lwalkSpeed,nil,nil,nil,nil)
				lT(LSK11,0,1.7*lwalkSpeed,nil,nil,nil,nil)
				lT(LF11,0,1.7*lwalkSpeed,0,lwalkSpeed,0,lwalkSpeed)
				lT(LK11,0,1.7*lwalkSpeed,0,lwalkSpeed,0,lwalkSpeed)
				
				lT(LS12,0,2.7*lwalkSpeed,nil,nil,nil,nil)
				lT(LK12,-15,2.7*lwalkSpeed,nil,nil,nil,nil)
				lT(LSK12,86,2.7*lwalkSpeed,nil,nil,nil,nil)
				lT(LF12,16,1.7*lwalkSpeed,0,lwalkSpeed,0,lwalkSpeed)
				lLegBoolean=false		
			end
			--</BHLEG>				
			lDT(LS10,LS09,15,3.7*lwalkSpeed,-9,walkSpeed,12)	
			lDT(LSK10,LSK09,-78,3.7*lwalkSpeed,nil,nil,5)			------------------------------------------
			lDT(LK10,LK09,13,4.7*lwalkSpeed,nil,nil,2)			------------------------------------------
			lDT(LF3,LF09,27,3.7*lwalkSpeed,nil,nil,1)
			
			Sleep(500)
			if boolWalking ==false then 
				lT(LS08,-5,2*lwalkSpeed,nil,nil,nil,nil)
				lT(LK08,-27,3.6*lwalkSpeed,nil,nil,nil,nil)
				------echo("Ccomender::2c")
				lT(LSK08,-19,4*lwalkSpeed,nil,nil,nil,nil)
				lT(LF1,49,8.2*lwalkSpeed,nil,nil,nil,nil)
				
			end
		end
		
		
		
		
		spPlaySoundFile("sounds/cComEnder/comEnderStep.wav",0.9)		
		llegs_down(false,0)
		if boolWalking== false then
			resetT(Legg4)
			resetT(Legg3)
			resetT(Legg5)
			resetT(Legg6)
		end
		while boolWalking== false do
			Sleep(50)
		end
	end
	
end

function legs_down(boolDelayed,Time)
	if boolDelayed==true then Sleep(Time) end
	------echo("Ccomender::8")
	T(LS08,0,7,0,7,0,7)
	T(LK08,0,7,0,7,0,7)
	------echo("Ccomender::8b")
	T(LSK08,0,7,0,7,0,7)
	T(LF1,0,7,0,7,0,7)
	------echo("Ccomender::8c")
	
	T(LS07,0,7,0,7,0,7)
	T(LK07,0,7,0,7,0,7)
	------echo("Ccomender::8d")
	T(LSK07,0,7,0,7,0,7)
	T(LF07,0,7,0,7,0,7)
	
	
	
	
end

function script.StartMoving()
	boolWalking=true
end



function script.StopMoving()
	boolWalking=false		
end

function idle(speed)
	Move(center,y_axis,-10,3.6)
	times=5/3
	rval=iRand(10,44)
	equiTurn(ARML,AS04,x_axis,rval,speed)
	rval=iRand(10,44)
	equiTurn(ARMR,AS03,x_axis,rval,speed)
	
	equiTurn(LS08,LK08,x_axis,-20,speed)
	equiTurn(LS07,LK07,x_axis,-20,speed)
	rSign=randSign()
	Turn(bb05,y_axis,math.rad(math.random(12,22)*rSign),speed)
	WaitForTurns(LS07,LK07,LS08,LK08,ARML,ARMR)
	WMove(center,y_axis,-10,3.6)
	
	equiTurn(LS08,LK08,x_axis,0,speed)
	equiTurn(LS07,LK07,x_axis,0,speed)
	equiTurn(ARML,AS04,x_axis,0,speed)
	equiTurn(ARMR,AS03,x_axis,0,speed)
	Turn(bb05,y_axis,math.rad(math.random(12,22)*rSign*-1),speed)
	WMove(center,y_axis,0,3.6)
	WaitForTurns(LS07,LK07,LS08,LK08,ARML,ARMR)
end

function smgFireAnimation(pitch) --Aproximated Time of Execution: 0.9333 Seconds. TODO: Tailor it so that Animationspeed autoadapts to weapontime
	SetSignalMask(SIG_SMG)
	
	
	for i=1, 7,1 do
		Turn(ARML, x_axis, math.rad(2.4*i), 39)
		Turn(ARMR, x_axis, math.rad(2.4*i), 39)
		Turn(AS04,x_axis,math.rad(-2.4*i)-pitch,39)
		Turn(AS03,x_axis,math.rad(-2.4*i)-pitch,39)
		
		
		Move(SMG2B03,z_axis,0,45)
		Move(SMG1B04,z_axis,0,45)
		Move(SMG2B04,z_axis,-6,90)
		Move(SMG1B03,z_axis,-6,90)
		EmitSfx(SMG_EMIT3,1030)
		EmitSfx(SMG_EMIT3,1027)
		EmitSfx(SMG_EMIT1,1027)
		WaitForMove(SMG1B04,z_axis)
		
		Move(SMG2B04,z_axis,0,45)
		Move(SMG1B03,z_axis,0,45)
		Move(SMG2B03,z_axis,-6,90)
		Move(SMG1B04,z_axis,-6,90)
		EmitSfx(SMG_EMIT1,1030)
		EmitSfx(SMG_EMIT4,1027)
		EmitSfx(SMG_EMIT2,1027)
		WaitForMove(SMG1B03,z_axis)
	end
	
	
	
	Sleep(350)
	Move(SMG2B04,z_axis,0,45)
	Move(SMG1B03,z_axis,0,45)
	Move(SMG2B03,z_axis,0,45)
	Move(SMG1B04,z_axis,0,45)
	
	
	
end

-- Equipment and progression. Only this unit script mutates the live suit.
local hull=UnitDefNames.ccomender
local baseLos
local ammo,capacity,stability=100,100,2
local scrap,jumping,escapeFrame=false,false,0
local reloads={}
local function publish(key,value)
    Spring.SetUnitRulesParam(unitID,key,value,{allied=true})
end

local function showParts(parts,n)
    for i=1,n or #parts do if parts[i] then Show(parts[i]) end end
end
local fittings={SUBMG=smg,SHOTGUN=cMagneto,GRENADE=gLauncher,SNIPER=cSniper,
    TANGLE=tangleGunT,SLICER=cFieldScooper,RAZOR=RazorDroneFactory,
    AROCKET=guidedMissile,GROCKET=unguidedMissile,EATER=Eater,FLARE={AmmoFlareGunTurret},
    AMMOFAC={AmmoFac}}

local function chassis()
    walkSpeed=1+0.25*rank.SPEED-0.05*rank.ARMOR
    SetUnitValue(COB.MAX_SPEED,math.floor(hull.speed*walkSpeed*2184.53))
    local legs={Legg3,Legg4,Legg5,Legg6}
    for i=1,rank.STABILITY do showParts(legs[i]) end
    if rank.STABILITY>0 then Show(fspine04); Show(fspine05) end
    if rank.STABILITY>2 then Show(fspine03); Show(bpine02) end
    for i=1,rank.ARMOR do
        Show(BaseArmor[i])
        showParts(overArmour[i].arms)
        for leg=1,2+rank.STABILITY do showParts(overArmour[i]["leg"..leg]) end
    end
end

-- A disabled 4,800-range sniper used to stop Fight orders while the
-- only equipped weapon was a 450-range SMG. Keep pathing in sync too.
local function setReach()
    local reach=0
    for n,entry in ipairs(spec.slots) do
        local level=rank[entry.key]
        local enabled=level>0 and (n>3 or level==n)
        local range=enabled and WeaponDefs[hull.weapons[n].weaponDef].range or 0
        Spring.SetUnitWeaponState(unitID,n,"range",range)
        reach=math.max(reach,range)
    end
    Spring.SetUnitMaxRange(unitID,reach)
    publish("jw_reach",reach)
end

local function apply(key)
    local level=rank[key]
    if key=="SPEED" or key=="ARMOR" or key=="STABILITY" then
        chassis()
    elseif key=="SENSORS" then
        Spring.SetUnitSensorRadius(unitID,"los",baseLos+350*level)
    elseif key=="RADAR" then
        Spring.SetUnitSensorRadius(unitID,"radar",150+250*level)
    elseif key=="AMMO" then
        capacity=100+50*level
        publish("jw_capacity",capacity)
    end
    if level>0 and fittings[key] then
        local limited=key=="AROCKET" or key=="GROCKET" or key=="EATER"
        showParts(fittings[key],limited and level or nil)
        if key=="TANGLE" then Spin(TangleRota,y_axis,-8,2) end
        if key=="SNIPER" then showParts(sniperAmmoTable) end
    end
    local entry=spec.keys[key]
    if entry.slots and level>0 and key~="GRENADE" then
        for _,n in ipairs(entry.slots) do
            Spring.SetUnitWeaponState(unitID,n,"reloadTime",reloads[n]/(1+0.25*(level-1)))
        end
    end
    publish("jw_rank_"..key,level)
end

function theActualUpgrade(request)
    local entry=spec.keys[request]
    local xp=Spring.GetUnitExperience(unitID)
    if not entry or not xp or xp<1 or rank[entry.key]>=entry.cap then return false end
    local key=entry.key
    rank[key]=rank[key]+1
    apply(key)
    if entry.slots then setReach() end
    Spring.SetUnitExperience(unitID,xp-1)
    return true
end

function restoreSuit(saved)
    for _,entry in ipairs(spec.list) do
        rank[entry.key]=saved[entry.key] or entry.start
        apply(entry.key)
    end
    ammo=capacity
    setReach()
end

local function maintain()
    local tick=0
    while true do
        tick=tick+1
        stability=math.min(6,stability+0.05*(1+rank.STABILITY/2))
        if tick%2==0 and ammo<capacity then
            local x,_,z=Spring.GetUnitPosition(unitID)
            for _,other in ipairs(Spring.GetUnitsInCylinder(x,z,125,Spring.GetUnitTeam(unitID))) do
                local def=Spring.GetUnitDefID(other)
                if (def==UnitDefNames.citadell.id or def==UnitDefNames.comendbonker.id)
                    and not Spring.GetUnitIsBeingBuilt(other) then
                    ammo=capacity
                    if def==UnitDefNames.comendbonker.id then
                        local hp,maxhp=Spring.GetUnitHealth(unitID)
                        Spring.SetUnitHealth(unitID,math.min(maxhp,hp+50))
                    end
                    break
                end
            end
        end
        if tick%6==0 then
            ammo=math.min(capacity,ammo+rank.AMMOFAC/10)
            if rank.STEALTH>0 and Spring.GetUnitIsCloaked(unitID) then
                Spring.AddUnitResource(unitID,"e",rank.STEALTH)
            end
        end
        publish("Ammonition",ammo)
        publish("jw_stability",stability)
        publish("jw_scrap",scrap and 1 or 0)
        Sleep(166)
    end
end

function pilotAim(angle)
    Turn(bb05,y_axis,angle,7)
    if rank.SNIPER>0 then Turn(sniper,y_axis,angle,4) end
end

local function escape(gx,gz,jets)
    local x,y,z=Spring.GetUnitPosition(unitID)
    if not gx then gx,_,gz=Spring.GetTeamStartPosition(Spring.GetUnitTeam(unitID)) end
    local dx,dz=gx-x,gz-z
    local reach=120*rank.EJECTPOD
    local fraction=math.min(1,reach/math.max(1,math.sqrt(dx*dx+dz*dz)))
    dx,dz=dx*fraction,dz*fraction
    local px,pz=x,z
    local lastX,lastZ=x,z
    local angle=Spring.GetUnitHeading(unitID)*math.pi/32768
    local height,v=0,0
    Spring.MoveCtrl.Enable(unitID)
    for i=1,60 do
        local t=math.min(1,i/45)
        if jets then
            local c=GG.PilotControl and GG.PilotControl[unitID]
            if c then
                angle=angle-c.turn*0.055
                local step=i<=45 and c.drive*reach/45 or 0
                px,pz=px+step*math.sin(angle),pz+step*math.cos(angle)
                px=math.max(1,math.min(Game.mapSizeX-1,px))
                pz=math.max(1,math.min(Game.mapSizeZ-1,pz))
            end
            if c and c.jets and i<=25 then v=math.min(7,v+1.6) else v=v-0.9 end
            height=math.max(0,height+v)
        else
            px,pz=x+t*dx,z+t*dz
            height=560*t*(1-t)
        end
        local ground=Spring.GetGroundHeight(px,pz)
        if ground>=0 and Spring.TestMoveOrder(hull.id,px,ground,pz,0,0,0,true,true,true) then
            lastX,lastZ=px,pz
        end
        if height<=0 and i>1 then break end
        Spring.MoveCtrl.SetPosition(unitID,px,ground+height,pz)
        Sleep(33)
    end
    Spring.MoveCtrl.SetPosition(unitID,lastX,Spring.GetGroundHeight(lastX,lastZ),lastZ)
    Spring.MoveCtrl.Disable(unitID)
    jumping=false
    chassis()
end

local function startEscape(gx,gz,jets)
    if jumping or rank.EJECTPOD==0 or Spring.GetGameFrame()<escapeFrame
        or Spring.GetUnitTransporter(unitID) or Spring.MoveCtrl.IsEnabled(unitID) then return end
    jumping=true
    escapeFrame=Spring.GetGameFrame()+900
    publish("jw_jump_ready",escapeFrame)
    StartThread(escape,gx,gz,jets)
end
function pilotJump(gx,gz,jets)
    local x,_,z=Spring.GetUnitPosition(unitID)
    if not jets and (gx-x)^2+(gz-z)^2>(120*rank.EJECTPOD)^2 then return end
    startEscape(gx,gz,jets)
end
local flashing=false
local function flash()
    flashing=true
    showParts(shields)
    Sleep(180)
    hideT(shields)
    flashing=false
end
function script.HitByWeapon(x,z,weapon,damage)
    if damage<=0 then return damage end
    -- Recoil recalculates maximum health when XP changes. Keep plating
    -- independent of experience so buying another upgrade cannot erase it.
    damage=damage/(1+0.25*rank.ARMOR)
    local hp,maxhp=Spring.GetUnitHealth(unitID)
    if rank.SHOTGUN>0 then scrap=true; Show(bullets) end
    if rank.ARMOR==4 and not flashing then StartThread(flash) end
    if rank.EJECTPOD>0 and not jumping and hp>damage and hp-damage<maxhp*0.25
       and Spring.GetGameFrame()>=escapeFrame and not Spring.GetUnitTransporter(unitID) then
        startEscape()
    end
    return damage
end

local function standby()
    Sleep(7000)
    spPlaySoundFile("sounds/cComEnder/comEnder"..math.random(1,5)..".wav",0.7)
    while true do
        if not boolWalking and not (GG.PilotControl and GG.PilotControl[unitID]) and not Spring.GetUnitCurrentCommand(unitID) then idle(0.15) end
        Sleep(1000)
    end
end
function script.Create()
    local team=Spring.GetUnitTeam(unitID)
    GG.ComEnders=GG.ComEnders or {}
    GG.ComEnders[team]=unitID
    GG.SuitRanks=GG.SuitRanks or {}
    GG.SuitRanks[unitID]=rank
    baseLos=math.max(700,Spring.GetUnitSensorRadius(unitID,"los"))
    for n=1,14 do reloads[n]=Spring.GetUnitWeaponState(unitID,n,"reloadTime") end
    resetT(piecesTable)
    hideT(piecesTable)
    showParts(basics)
    for _,parts in ipairs(allWeaponsPieces) do hideT(parts) end
    Hide(AmmoFac)
    for i=basicsStart,#basics do Spin(basics[i],x_axis,math.rad(42*(-1)^i),0.01) end
    for _,entry in ipairs(spec.list) do apply(entry.key) end
    setReach()
    StartThread(alwaysWatching)
    StartThread(walkTheDog)
    StartThread(maintain)
    StartThread(standby)
end

function script.StopBuilding() SetUnitValue(COB.INBUILDSTANCE,0) end
function script.Killed(recentDamage,maxHealth)
    explodeT(piecesTable,SFX.FALL+SFX.FIRE,math.random(1,3))
    createCorpseCUnitGeneric(recentDamage)
    return 1
end

-- Recoil owns reload timers. Aiming never reserves a shared lock or spends ammo.
local muzzles={glaunch,glaunch,glaunch,sniper,SMG_EMIT1,Eater[1],MagneticSh,You,
    AmmoFlareGunTurret,cFieldScooper[1],You,TangleGun,guidedMissile[1],unguidedMissile[1]}
local rounds={1,1,1,0.5,0.1,1,1,0.1,3,1,0.1,0.1,0.1,0.1}
local recoil={0.35,0.35,0.35,0.5,0.1,0.25,0.35,0.25,0.1,0,0.05,0.05,0.05,0.05}
local function ready(n)
    local rider=GG.PilotControl and GG.PilotControl[unitID]
    if rider and (not rider.fire or not rider.slots[n]) then return false end
    local level=rank[spec.slots[n].key]
    if level==0 or jumping or stability<1 or ammo+1e-6<rounds[n] then return false end
    if n<=3 then return level==n end
    if n==7 then return scrap end
    return true
end
local function cycleBolt()
    Move(pin,z_axis,3,190)
    Move(Bolt,z_axis,-40,68)
    WaitForMove(Bolt,z_axis)
    Show(Case)
    Explode(Case,SFX.FALL+SFX.NO_HEATCLOUD)
    Hide(Case)
    Move(pin,z_axis,0,19)
    Move(Bolt,z_axis,0,68)
    Turn(drum,z_axis,math.rad(sniperAmmoIterator*-13),15)
    sniperAmmoIterator=sniperAmmoIterator%12+1
end
local function loadGrenade()
    Move(gGrenade,z_axis,55,175)
    WaitForMove(gGrenade,z_axis)
    Hide(gGrenade)
    Move(gGrenade,z_axis,-5,0)
    Show(gGrenade)
    Move(gGrenade,z_axis,0,3)
end
local function slice()
    EmitSfx(muzzles[10],1028)
    Sleep(1300)
    EmitSfx(muzzles[10],1029)
end
local function mount(n)
    local turnPitch=0
    script["QueryWeapon"..n]=function() return muzzles[n] end
    script["AimFromWeapon"..n]=function() return n==4 and sniper or You end
    script["AimWeapon"..n]=function(heading,pitch)
        if not ready(n) then return false end
        turnPitch=pitch
        if n<=3 then
            Turn(glaunch,y_axis,heading,3)
            Turn(glaunch,x_axis,-pitch,3)
        elseif n==4 then
            gSniperHeading,gSniperPitch=heading,pitch
            Turn(sniper,y_axis,heading,4)
            Turn(sniper,x_axis,-pitch,4)
        elseif n==5 then
            Turn(bb05,y_axis,heading,7)
        elseif n==12 then
            Turn(TangleGun,y_axis,heading,5)
        end
        return true
    end
    script["BlockShot"..n]=function()
        if not ready(n) then return true end
        if n==8 and GG.NotifyBlockShot then return GG.NotifyBlockShot(unitID,n) end
        return false
    end
    script["FireWeapon"..n]=function()
        ammo=math.max(0,ammo-rounds[n])
        stability=math.max(0,stability-recoil[n])
        if n<=3 then StartThread(loadGrenade)
        elseif n==4 then StartThread(cycleBolt)
        elseif n==5 then Signal(SIG_SMG); StartThread(smgFireAnimation,turnPitch)
        elseif n==7 then scrap=false; Hide(bullets)
        elseif n==8 and GG.TractorShot then GG.TractorShot(unitID)
        elseif n==10 then StartThread(slice)
        elseif n==12 then EmitSfx(TangleGun,1031) end
        return true
    end
end
for n=1,14 do mount(n) end
