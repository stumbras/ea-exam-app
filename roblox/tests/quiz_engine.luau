-- Offline test for the quiz engine (run with: lune run tests/quiz_engine.luau from roblox/).
local Quiz = require("../src/shared/QuizEngine")
local Bank = require("../src/shared/QuestionBank")
local fails = 0
local function check(cond: boolean, msg: string) if not cond then fails += 1; print("FAIL " .. msg) end end
math.randomseed(42)
for subject, rows in Bank do
	check(#rows >= 20, subject .. " has at least 20 questions")
	for level = 0, 60, 3 do
		local round = Quiz.pickRound(rows, subject, level, math.random, {})
		check(#round == Quiz.QUESTIONS_PER_ROUND, subject .. " round size at level " .. level)
		for _, q in round do
			check(#q.choices == 4, subject .. " has 4 choices")
			check(table.find(q.choices, q.answer) ~= nil, subject .. " answer is among choices")
		end
	end
	local _, m = Quiz.tierFor(rows, 200)
	check(m, subject .. " mastery after the top tier")
	check(Quiz.timeLimit(rows, 200) ~= nil, subject .. " mastery has a time limit")
end
for level = 0, 120, 7 do
	local q = Quiz.mathQuestion(level, math.random)
	check(table.find(q.choices, q.answer) ~= nil, "math answer among choices at level " .. level)
	local seen = {}
	for _, c in q.choices do check(not seen[c], "math choices unique at level " .. level); seen[c] = true end
end
check(Quiz.passed(4) and not Quiz.passed(3), "pass rule is 4 of 5")
print(if fails == 0 then "ALL QUIZ TESTS PASSED" else (fails .. " FAILED"))
if fails > 0 then error("tests failed") end
