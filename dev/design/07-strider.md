# The Strider carries its weight

The CentrAIl Strider is a high, deliberate tripod with three pointed feet. Let the body pass over a planted foot. Lift only one foot at a time. Show the machine folding on arrival, breathing and surveying at rest, lowering to fire the warp cannon and collapsing on death.

[Beyond All Reason's animation notes](https://www.beyondallreason.info/news/50-upgraded-unit-animations-using-inverse-kinematics) describe posing from the feet in Blender and adjusting playback to actual travel. [The Shiva script](https://github.com/beyond-all-reason/Beyond-All-Reason/blob/master/scripts/Units/corshiva.bos) shows a speed-dependent gait and a controlled transition to rest. Journeywar changes the ground during play, so solve each foot against the current terrain in the simulation. A stopped Strider should react when a nearby drill changes its footing.

* Measure each segment in the existing model. The three chains differ. Put the empty sensor pieces at the lowest mesh vertices so checks measure the visible tips.
* Store planted contact positions in world coordinates. Choose a step from displacement, including rotation in place. Lead with measured speed, lift over intervening ground and settle the feet after a stop.
* Keep the last link vertical and the knee bent outward. Lower the body when the downhill foot needs more reach. Clamp impossible targets on cliffs and recover as soon as the terrain permits.
* Use a single pose controller. Aim, recoil and idle can request a stance. Only death takes the legs away from it. Leave movement orders, costs, weapon damage and reload times alone.
* Measure foot height, slide, number of supporting legs and recovery through a turn, a halt and a change of ground height. Check both the geometry and Recoil's piece transforms.
