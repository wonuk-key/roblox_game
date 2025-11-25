-- Math Questions Module
-- Generates random math questions based on difficulty

local MathQuestions = {}

-- Question types
MathQuestions.QuestionTypes = {
	ADDITION = "Addition",
	SUBTRACTION = "Subtraction",
	MULTIPLICATION = "Multiplication"
}

-- Difficulty levels
MathQuestions.Difficulty = {
	EASY = 1,    -- 1-2학년: 한 자리 수
	MEDIUM = 2,  -- 3-4학년: 두 자리 수
	HARD = 3     -- 5-6학년: 세 자리 수 또는 복잡한 계산
}

-- Generate a random number based on difficulty
local function getRandomNumber(difficulty)
	if difficulty == MathQuestions.Difficulty.EASY then
		return math.random(1, 10)
	elseif difficulty == MathQuestions.Difficulty.MEDIUM then
		return math.random(10, 50)
	elseif difficulty == MathQuestions.Difficulty.HARD then
		return math.random(20, 100)
	end
	return math.random(1, 10)
end

-- Generate addition question
local function generateAddition(difficulty)
	local num1 = getRandomNumber(difficulty)
	local num2 = getRandomNumber(difficulty)
	local answer = num1 + num2

	return {
		question = num1 .. " + " .. num2 .. " = ?",
		answer = answer,
		type = MathQuestions.QuestionTypes.ADDITION
	}
end

-- Generate subtraction question
local function generateSubtraction(difficulty)
	local num1 = getRandomNumber(difficulty)
	local num2 = getRandomNumber(difficulty)

	-- Make sure num1 is larger for positive result
	if num1 < num2 then
		num1, num2 = num2, num1
	end

	local answer = num1 - num2

	return {
		question = num1 .. " - " .. num2 .. " = ?",
		answer = answer,
		type = MathQuestions.QuestionTypes.SUBTRACTION
	}
end

-- Generate multiplication question
local function generateMultiplication(difficulty)
	local num1, num2

	if difficulty == MathQuestions.Difficulty.EASY then
		num1 = math.random(1, 5)
		num2 = math.random(1, 5)
	elseif difficulty == MathQuestions.Difficulty.MEDIUM then
		num1 = math.random(2, 12)
		num2 = math.random(2, 12)
	else
		num1 = math.random(5, 15)
		num2 = math.random(5, 15)
	end

	local answer = num1 * num2

	return {
		question = num1 .. " × " .. num2 .. " = ?",
		answer = answer,
		type = MathQuestions.QuestionTypes.MULTIPLICATION
	}
end

-- Generate wrong answers for multiple choice
local function generateWrongAnswers(correctAnswer, difficulty)
	local wrongAnswers = {}
	local offset = difficulty == MathQuestions.Difficulty.EASY and 5 or 10

	-- Generate 2 wrong answers
	for i = 1, 2 do
		local wrongAnswer
		repeat
			-- Create plausible wrong answers (close to correct answer)
			local variation = math.random(-offset, offset)
			if variation == 0 then variation = offset end
			wrongAnswer = correctAnswer + variation
		until wrongAnswer ~= correctAnswer and wrongAnswer > 0 and not table.find(wrongAnswers, wrongAnswer)

		table.insert(wrongAnswers, wrongAnswer)
	end

	return wrongAnswers
end

-- Main function to generate a question
function MathQuestions.GenerateQuestion(difficulty, questionType)
	difficulty = difficulty or MathQuestions.Difficulty.EASY

	local questionData

	-- If no type specified, choose randomly
	if not questionType then
		local types = {
			MathQuestions.QuestionTypes.ADDITION,
			MathQuestions.QuestionTypes.SUBTRACTION
		}

		-- Add multiplication for medium and hard difficulty
		if difficulty >= MathQuestions.Difficulty.MEDIUM then
			table.insert(types, MathQuestions.QuestionTypes.MULTIPLICATION)
		end

		questionType = types[math.random(1, #types)]
	end

	-- Generate question based on type
	if questionType == MathQuestions.QuestionTypes.ADDITION then
		questionData = generateAddition(difficulty)
	elseif questionType == MathQuestions.QuestionTypes.SUBTRACTION then
		questionData = generateSubtraction(difficulty)
	elseif questionType == MathQuestions.QuestionTypes.MULTIPLICATION then
		questionData = generateMultiplication(difficulty)
	end

	-- Generate wrong answers
	local wrongAnswers = generateWrongAnswers(questionData.answer, difficulty)

	-- Create answer choices (1 correct + 2 wrong)
	local choices = {questionData.answer}
	for _, wrongAnswer in ipairs(wrongAnswers) do
		table.insert(choices, wrongAnswer)
	end

	-- Shuffle choices
	for i = #choices, 2, -1 do
		local j = math.random(i)
		choices[i], choices[j] = choices[j], choices[i]
	end

	questionData.choices = choices

	return questionData
end

-- Get difficulty based on stage number
function MathQuestions.GetDifficultyForStage(stageNumber)
	if stageNumber <= 3 then
		return MathQuestions.Difficulty.EASY
	elseif stageNumber <= 7 then
		return MathQuestions.Difficulty.MEDIUM
	else
		return MathQuestions.Difficulty.HARD
	end
end

return MathQuestions
