-- Each chapter is self-contained. The director owns each reader's progress.
local Chapters = {
	[0] = {
		title = "무영역", number = "무영야담", offset = 0, startZ = 170,
		objectives = {"궁궐 마당의 홍살문 아래로 걸어 들어가세요."},
		opening = "막차가 끊긴 뒤, 누군가 문틈으로 기차표 두 장을 밀어 넣었다. 두 장 모두 사라진 동생의 이름이 적혀 있었다.",
		notes = {
			Note1 = "실종: 한여울(9세). 밤 11시 58분 승강장에서 마지막으로 목격. 작은 빨간 리본. 보시더라도 이름을 두 번 부르지 마십시오.",
			Note2 = "2번 승강장 벤치에 긁힌 글씨: “막차는 무언가를 잃어버린 사람 앞에서만 선다.”",
		},
	},
	[1] = {
		title = "우물 속의 달", number = "제1장", offset = 420, startZ = 30,
		objectives = {"왼쪽 우물에서 여울이의 빨간 리본을 찾으세요.", "리본에 수놓인 순서대로 서낭당 방울을 울리세요.", "등불을 따라 남쪽 문으로 돌아가세요."},
		opening = "우물은 몇 해째 말라 있었다. 그런데 여울이가 사라진 밤, 두레박이 물에 떨어지는 소리를 들었다.",
		clue = "리본에 수놓인 글: “새가 물을 마시러 내려와 달을 물고 갔네.”",
		ending = "작은 고무신 한 짝이 문턱 너머로 떨어졌다. 안쪽에 동생의 글씨가 있었다. “무영초등학교 3학년 한여울.”",
		checkpoint = 13,
		notes = {
			Note1 = "두 번 덧칠된 서낭당 규칙: 달이 진 뒤에는 물을 긷지 말 것. 우물은 누가 마셨는지 기억한다.",
			Note2 = "아이의 일기장 한 장: “우물 속 여자아이가 내 그림자를 빌려 달라고 했다. 딱 하룻밤만이라고 했다.”",
		},
		patrol = {{3,-16},{3,12},{-11,13},{-11,-10},{-4,-23},{4,-22}},
	},
	[2] = {
		title = "마지막 출석", number = "제2장", offset = 840, startZ = 32,
		objectives = {"왼쪽 3학년 1반 교실에서 출석부를 읽으세요.", "오른쪽 숙직실에서 비상 전원을 켜세요.", "방송실에서 사라진 학생의 이름이 붙은 마이크를 쓰세요.", "복도 북쪽 끝의 비상구로 나가세요."},
		opening = "학교는 십 년 전에 문을 닫았다. 그런데 오늘 아침 누군가 숙직 일지에 서명했다. 텅 빈 복도 끝에서 선생님이 출석을 부르고 있다.",
		clue = "출석부에는 “한○울”이라고 적혀 있다. 숙직 일지에 끼워진 쪽지에 빠진 글자 “여”가 있다.",
		ending = "운동장 스피커에서 동생의 목소리가 흘러나왔다. “다음 역에서 내려.” 울타리 너머, 전조등 불빛이 빈 선로를 비췄다.",
		checkpoint = 8,
		notes = {
			Note1 = "숙직 일지, 야간: 3학년 1반에서 또 출석 부르는 소리가 남. 그 반은 십 년째 학생이 없음.",
			Note2 = "구겨진 교사 메모: “새 학급 사진에서 한여울만 그림자가 없다. 사진사는 조명이 뒤에 있었다고 한다.”",
		},
		caught = "분필처럼 하얀 손이 눈을 가린다. 어디선가 연필이 내 이름에 표시를 한다. 정신을 차려 보니 복도 끝이다.",
		patrol = {{0,-29},{0,-16},{12,-16},{0,-16},{0,16},{-13,16},{0,16},{0,0}},
	},
	[3] = {
		title = "다음 역", number = "제3장", offset = 1260, startZ = 40, checkpoint = 18,
		notes = {
			Note1 = "선반에 묶인 분실물 꼬리표: 그림자 한 개, 어린이 크기. 무영역에서 찾아갈 것.",
			Note2 = "좌석에 남겨진 표, 펀치 자국 두 개: 무영 → 무영. 돌아오는 표: 없음.",
		},
		objectives = {"맨 뒤 칸에서 7번 좌석을 찾으세요.", "그림자가 없는 승객을 찾으세요. [F]로 손전등을 켜고 끕니다. 불빛은 그림자를 비추지만, 당신도 드러냅니다.", "맨 앞 칸의 비상 제동 손잡이를 당기세요.", "앞문으로 내리세요."},
		opening = "아무도 표를 팔지 않았다. 차장실은 비어 있었고, 승객들은 모두 통로를 보고 앉아 있었다. 마치 나를 기다리고 있었던 것처럼.",
		clue = "7번 좌석 표 조각에 연필로 쓴 글: “이 열차의 모두가 무영에서 무언가를 잃었다. 그중 단 한 사람만 그림자를 잃었다. 그 여자에게 돌아가는 표를 달라고 해.”",
		ending = "문이 열리자 무영역이었다. 같은 등불, 멈춘 같은 시계. 동생이 역 이름판 아래 서 있었고, 발밑에 긴 그림자가 드리워 있었다. 내 발밑을 내려다보았다. 아무것도 없었다.",
		caught = "차가운 손가락이 눈을 가린다. 객차에 불이 다시 들어오자, 나는 다시 맨 뒤 칸에 앉아 있다.",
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
				return step,0,"방울 소리가 끊겼다. 노래의 첫 구절부터 다시 시작하세요.", "wrong"
			end
			if count == 2 then return 3,0,"마지막 소리가 잦아들자, 남쪽 문의 빗장이 풀리는 소리가 났다.","unlock" end
			return step,count+1,({"우물 깊은 곳에서 새 우는 소리가 난다.","물방울 하나가 수면 위로 떨어진다."})[count+1],"bell"
		elseif key == "VillageExit" and step == 3 then
			return step,count,Chapters[1].ending,"end"
		end
	elseif ch == 2 then
		if key == "Roll" then
			return math.max(step,2),count,"마지막 줄에 “한○울”이라고 적혀 있다. 찢어진 자리를 숙직실 도장이 덮고 있다.","clue"
		elseif key == "Power" and step >= 2 then
			return math.max(step,3),count,Chapters[2].clue,"clue"
		elseif step == 3 and table.find({"Voice1","Voice2","Voice3"},key) then
			if key == "Voice2" then return 4,0,"“한여울?” 작은 목소리가 대답한다. “네.” 비상문이 딸깍 열린다.","unlock" end
			return step,count,"모르는 목소리가 대답한다. 찢어진 출석부와 숙직 일지를 맞춰 보세요.","wrong"
		elseif key == "SchoolExit" and step == 4 then
			return step,count,Chapters[2].ending,"end"
		end
	elseif ch == 3 then
		if key == "Stub" then
			return math.max(step,2),count,Chapters[3].clue,"clue"
		elseif step == 2 and string.match(key,"^Passenger") then
			if key == Chapters.shadowless then
				return 3,0,"그 여자는 고개를 들지 않는다. 차가운 손이 표 한 장을 쥐여 준다. ‘무영행 편도’. 등 뒤에서 불빛이 꺼지기 시작한다.","clue"
			end
			return step,count,"그것의 그림자가 바닥에 길게 늘어진다. 천천히, 머리가 손전등 쪽으로 돌아간다.","wrong"
		elseif key == "Brake" and step == 3 then
			return 4,0,"바닥 아래에서 쇳소리가 비명처럼 울린다. 열차가 덜컹이며 멈추고, 앞문이 열린다.","unlock"
		elseif key == "TrainExit" and step == 4 then
			return step,count,Chapters[3].ending,"end"
		end
	end
	return step,count,Chapters[ch].objectives[step],"hint"
end
return Chapters
