-- Both chapters are self-contained. The director owns each reader's progress.
local Chapters = {
	[0] = {
		title = "Muyeong Station", number = "Shadowless Tales", offset = 0, startZ = 170,
		objectives = {"Walk in under a red gate in the palace court."},
		opening = "Two tickets slipped under my door after the last train. Both bore my missing sister’s name.",
		notes = {
			Note1 = "MISSING: Han Yeoul, 9. Last seen on the platform at 23:58. Small red ribbon. If you see her, do not call her name twice.",
			Note2 = "Scratched into the bench on Platform 2: “The last train only stops for people who have lost something.”",
		},
	},
	[1] = {
		title = "The Moon in the Well", number = "Chapter I", offset = 420, startZ = 30,
		objectives = {"Find Yeoul’s red ribbon at the well on the left.", "Ring the shrine bells in the order sewn into the ribbon.", "Follow the lanterns back to the south gate."},
		opening = "The well had been dry for years. The night Yeoul vanished, I heard the bucket splash.",
		clue = "Stitched into the ribbon: “A bird flew down to drink the water and carried off the moon.”",
		ending = "A little rubber shoe fell across the threshold. Inside, in my sister’s handwriting: “Yeoul Han, Grade 3, Muyeong Elementary.”",
		checkpoint = 13,
		notes = {
			Note1 = "Shrine rule, painted over twice: Do not draw water after the moon sets. The well remembers who drank.",
			Note2 = "A child’s diary page: “The girl in the well asked to borrow my shadow. I said only for one night.”",
		},
		patrol = {{3,-16},{3,12},{-11,13},{-11,-10},{-4,-23},{4,-22}},
	},
	[2] = {
		title = "Last Roll Call", number = "Chapter II", offset = 840, startZ = 32,
		objectives = {"Read the register in Room 3-1, on the left.", "Restore backup power in the Duty Office on the right.", "Use the PA Room microphone marked with the missing student’s name.", "Leave through the fire exit at the north end of the hall."},
		opening = "The school closed ten years ago. Someone signed the duty log this morning. Down the empty hall, a teacher is taking attendance.",
		clue = "The register reads “Y__ul Han.” A scrap in the duty log bears the missing letters, E and O, in that order.",
		ending = "My sister’s voice came over the yard speakers. “Get off at the next station.” Beyond the fence, a headlight lit the empty tracks.",
		checkpoint = 8,
		notes = {
			Note1 = "Duty log, night shift: Roll call heard from Room 3-1 again. No class has been enrolled there for ten years.",
			Note2 = "Teacher’s note, crumpled: “In the new class photo, Han Yeoul has no shadow. The photographer says the lamp was behind her.”",
		},
		caught = "Chalk-white hands close over your eyes. Somewhere a pencil ticks your name. You wake at the end of the hall.",
		patrol = {{0,-29},{0,-16},{12,-16},{0,-16},{0,16},{-13,16},{0,16},{0,0}},
	},
	[3] = {
		title = "The Next Station", number = "Chapter III", offset = 1260, startZ = 40, checkpoint = 18,
		notes = {
			Note1 = "Lost-property tag tied to the luggage rack: ONE SHADOW, CHILD-SIZED. TO BE COLLECTED AT MUYEONG.",
			Note2 = "A ticket left on the seat, punched twice: Muyeong to Muyeong. Return journey: none.",
		},
		objectives = {"Find seat 7 in the rear carriage.", "Find the passenger who casts no shadow. [F] toggles your lamp: it shows shadows, and it shows you.", "Pull the emergency brake in the front carriage.", "Step off through the front door."},
		opening = "Nobody sold me a ticket. The conductor’s booth was empty, and every passenger sat facing the aisle, as if they had been waiting for me.",
		clue = "Pencilled on the stub for seat 7: “Everyone on this train lost something at Muyeong. Only one of them lost her shadow. Ask her for the return ticket.”",
		ending = "The doors opened onto Muyeong Station. Same lanterns, same stopped clock. My sister stood under the nameboard with a long shadow at her feet. I looked down at mine. There was nothing there.",
		caught = "Cold fingers close over your eyes. When the carriage lights return, you are sitting in the rear car again.",
		patrol = {{0,-38},{0,-8},{0,24},{0,-8}},
	},
}
local bells = {"Bird","Water","Moon"}
function Chapters.act(ch, step, count, key)
	if ch == 1 then
		if key == "Ribbon" then
			return math.max(step,2), count, Chapters[1].clue, "clue"
		elseif table.find(bells,key) and step == 2 then
			if key ~= bells[count+1] then
				return step,0,"The bells fall silent. Start again with the first line of the song.", "wrong"
			end
			if count == 2 then return 3,0,"As the last note fades, the bolt slides back at the south gate.","unlock" end
			return step,count+1,({"A bird calls from deep inside the well.","A single drop breaks the surface of the water."})[count+1],"bell"
		elseif key == "VillageExit" and step == 3 then
			return step,count,Chapters[1].ending,"end"
		end
	elseif ch == 2 then
		if key == "Roll" then
			return math.max(step,2),count,"The last line reads “Y__ul Han.” The Duty Office stamp covers the torn edge.","clue"
		elseif key == "Power" and step >= 2 then
			return math.max(step,3),count,Chapters[2].clue,"clue"
		elseif step == 3 and table.find({"Voice1","Voice2","Voice3"},key) then
			if key == "Voice2" then return 4,0,"“Yeoul Han?” A small voice answers, “Here.” The fire door clicks open.","unlock" end
			return step,count,"A stranger answers. Check the torn register against the duty log.","wrong"
		elseif key == "SchoolExit" and step == 4 then
			return step,count,Chapters[2].ending,"end"
		end
	elseif ch == 3 then
		if key == "Stub" then
			return math.max(step,2),count,Chapters[3].clue,"clue"
		elseif step == 2 and string.match(key,"^Passenger") then
			if key == Chapters.shadowless then
				return 3,0,"She never looks up. A cold hand presses a ticket into yours: MUYEONG, ONE WAY. Behind you, the lights begin to fail.","clue"
			end
			return step,count,"Its shadow stretches across the floor. Slowly, its head turns toward your lamp.","wrong"
		elseif key == "Brake" and step == 3 then
			return 4,0,"Steel screams under the floor. The train shudders to a halt, and the front doors slide apart.","unlock"
		elseif key == "TrainExit" and step == 4 then
			return step,count,Chapters[3].ending,"end"
		end
	end
	return step,count,Chapters[ch].objectives[step],"hint"
end
return Chapters
