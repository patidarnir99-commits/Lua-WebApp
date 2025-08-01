---------------------------------------------------------------------------------
---------------------------------------------------------------------------------
-- Set content type
ngx.header["Content-Type"] = "text/html"
---------------------------------------------------------------------------------
---------------------------------------------------------------------------------
-- Start HTML
ngx.say([[
<html>
<head>
    <style>
        body {
            background-color: #A5CCD7;  /* Light blue with a darker tone */
            font-family: Arial, sans-serif;
        }
        h1 {
            color: #333;
        }
        table {
            background-color: white;
            border: 1px solid #ccc;
            border-collapse: collapse;
        }
        th, td {
            padding: 8px 12px;
            border: 1px solid #ccc;
        }
        .btn-container {
            margin: 20px 0;
        }
        .button {
            background-color: #007BFF;
            color: white;
            padding: 10px 20px;
            text-decoration: none;
            border-radius: 5px;
        }
    </style>
</head>
<body>
]])
---------------------------------------------------------------------------------
---------------------------------------------------------------------------------
Rst = {}     -- Passed students
Fail = {}    -- Failed students
---------------------------------------------------------------------------------
---------------------------------------------------------------------------------
function StudentDataSort(std)
	-- Function to sort students based on marks - dividing into pass and fail case and storing into table.
for i = 1, #std do                                   -- Iterate through each student in the input table
	if std[i].score > 40 then                        -- Check if the student scored more than 40 (Pass)
		table.insert(Rst, {                          -- Add the student to the 'Rst' (Passed students) table
		name = string.upper(std[i].name),        -- Convert name to uppercase
		score = std[i].score,                    -- Keep the original score
		status = "PASS"                          -- Add status as "PASS"
		})
	else                                             
		table.insert(Fail, {                         -- Else, add the student to the 'Fail' table
		name = string.upper(std[i].name),        -- Convert name to uppercase
		score = std[i].score,                    -- Keep the original score
		status = "FAIL"                          -- Add status as "FAIL"
		})
		end
	end
end
---------------------------------------------------------------------------------
---------------------------------------------------------------------------------
function AssignRanks()
	-- Based on from highets to lower marks ranking
	table.sort(Rst, function(a, b) return a.score > b.score end)  -- Sort the passed students in descending order of score
	local rank = 1                                                -- Initialize rank counter
	for i = 1, #Rst do                                            -- Iterate through the sorted student list
		if i > 1 and Rst[i].score == Rst[i - 1].score then        -- If the current score equals the previous score
			Rst[i].rank = Rst[i - 1].rank                         -- Assign the same rank as the previous student
		else
			Rst[i].rank = rank                                    -- Otherwise, assign current rank
			rank = rank + 1                                       -- Increment the rank counter
		end
	end
end
---------------------------------------------------------------------------------
---------------------------------------------------------------------------------
function GradeDivision()
	-- classification of passed students inton 3 groups - A , B and C
    A, B, C = {}, {}, {}                                           -- Initialize grade tables
	for _, m in ipairs(Rst) do                                    -- Iterate through all passed students
		if m.score >= 90 then                                     -- Grade A: Score 90 and above
			table.insert(A, m)                                    -- Insert into A
		elseif m.score > 70 then                                  -- Grade B: Score between 71 and 89
			table.insert(B, m)                                    -- Insert into B
		else                                                      -- Grade C: Score 70 or below
			table.insert(C, m)                                    -- Insert into C
		end
	end
end
---------------------------------------------------------------------------------
---------------------------------------------------------------------------------
local uri = ngx.var.uri

-- Table rendering
local function render(students_to_show, title)
    ngx.header["Content-Type"] = "text/html"
    ngx.say("<html><head><title>" .. title .. "</title></head><body style='font-family:Arial;'>")
    -- ngx.say("<h2 style='text-align:center;'>" .. title .. "</h2>")
	ngx.say("<h2 style= 'background-color: #153D8A; color: rgb(255, 255, 255); padding: 10px 20px; text-align: center; border-radius: 10px; font-family: Arial, sans-serif;box-shadow: 2px 2px 50px #aaa;'>"..  title  .."</h2>")    ngx.say("<table border='1' cellpadding='8' style='margin:auto; border-collapse:collapse;'>")

    if title == "Passed &#9989 Students (Saved to file)" or
                title == "Grade A list" or
                title == "Grade B list" or
                title == "Grade C list" or
                title == "Passed Students &#9989 (full report)" then
        ngx.say("<tr><th>Name</th><th>Score</th><th>Rank</th><th>Status</th></tr>")
        for _, s in ipairs(students_to_show) do
            ngx.say("<tr><td>" .. s.name .. "</td><td style='color:grey;'>" .. s.score .. "</td><td>" .. s.rank .. "</td><td style='color:green;'>" .. s.status .. "</td></tr>")
        end
    elseif title == "All &#127891 Students" then
        ngx.say("<tr><th>Name</th><th>Score</th></tr>")
        for _, s in ipairs(students_to_show) do
            ngx.say("<tr><td>" .. s.name .. "</td><td style='color:grey;'>" .. s.score .."</td></tr>")
        end
    else
        ngx.say("<tr><th>Name</th><th>Score</th><th>Status</th></tr>")
        for _, s in ipairs(students_to_show) do
        ngx.say("<tr><td>" .. s.name .. "</td><td style='color:grey;'>" .. s.score .. "</td><td style='color:red;'>" .. s.status .. "</td></tr>")
    end
end
    ngx.say("</table></body></html>")
end
---------------------------------------------------------------------------------
---------------------------------------------------------------------------------
-- Write passed students to file
function WritePassedToFile()
    local file = io.open("E:/LUA/Output/PassedStudent.txt", "w")
    if file then
        file:write("*************** PASSED STUDENTS ***************\n")
        for _, s in ipairs(Rst) do
            file:write("--------------------\n")
            file:write("Name   = " .. s.name .. "\n")
            file:write("Score  = " .. s.score .. "\n")
            file:write("Status = " .. s.status .. "\n")
            file:write("Rank   = ", s.rank, "\n")
        end
        file:close()
    else
        ngx.log(ngx.ERR, "❌ Failed to write passed student file.")
    end
end
---------------------------------------------------------------------------------
---------------------------------------------------------------------------------
-- Write failed students to a file
local function WriteFailedToFile()
    local file = io.open("E:/LUA/Output/FailedStudent.txt", "w")  -- Create/open the file in write mode
    if file then
        file:write("*************** FAILED STUDENTS ***************\n")
        for _, s in ipairs(Fail) do
            file:write("--------------------\n")
            file:write("Name   = ", s.name, "\n")
            file:write("Score  = ", s.score, "\n")
            file:write("Status = ", s.status, "\n")
        end
        file:close()
        -- print("✅ Failed students written to FailedStudent.txt")
    else
        -- print("❌ Failed to write FailedStudent.txt")
        ngx.log(ngx.ERR, "❌ Failed to write failed student file.")
    end
end
---------------------------------------------------------------------------------
---------------------------------------------------------------------------------
function ShowGrades()
    -- Showing students classification based on A , B and C group and storing into related file.
    local file = io.open("E:/LUA/Output/GradingResult.txt", "w") -- Open the grading result file in write mode

    if file then
        file:write("*************** GRADE WISE LIST OF STUDENTS ***************\n") -- Write main title

        file:write("\n******************** Grade A ********************\n") -- Write Grade A title
        file:write("--------------------------------------------------------------------\n") -- Separator line
        file:write("Total Number of Students in Grade A = "..#A)

        for _, s in ipairs(A) do
            file:write("Name = ", s.name, " | Score = ", s.score, " | Rank = ", s.rank , "\n") -- Write student data
            file:write("--------------------------------------------------------------------\n") -- Separator
        end

        file:write("\n******************** Grade B ********************\n") -- Grade B header
        file:write("--------------------------------------------------------------------\n")
        file:write("Total Number of Students in Grade B = "..#B)

        for _, s in ipairs(B) do
            file:write("Name = ", s.name, " | Score = ", s.score, " | Rank = ", s.rank, "\n") -- Write to file
            file:write("--------------------------------------------------------------------\n")
        end

        file:write("\n******************** Grade C ********************\n") -- Grade C header
        file:write("--------------------------------------------------------------------\n")
        file:write("Total Number of Students in Grade C = "..#C)

        for _, s in ipairs(C) do
            file:write("Name = ", s.name, " | Score = ", s.score, " | Rank = ", s.rank, "\n") -- Write to file
            file:write("--------------------------------------------------------------------\n")
        end

        file:close() -- Close the output file
        -- print(COLOR_GREEN.."✅ Output written to GradingResult.txt"..COLOR_RESET) -- Print success message
    else
        -- print(COLOR_RED.."❌ Failed to open file for writing."..COLOR_RESET) -- Print failure message
         ngx.log(ngx.ERR, "❌ Failed to write student grade wise list file.")
    end
end
---------------------------------------------------------------------------------
---------------------------------------------------------------------------------
function ShowTopper()
    -- To get the topper of the student data
    flag1 = 0;                                                        -- Flag for 1st rank printed or not
    flag2 = 0;                                                        -- Flag for 2nd rank printed or not
    flag3 = 0;                                                        -- Flag for 3rd rank printed or not
    ngx.header["Content-Type"] = "text/html"
    ngx.say("<html><head><title>" .. "Topper List " .. "</title></head><body style='font-family:Arial;'>")

    for _, s in ipairs(Rst) do                                        -- Loop through all passed students
        -- Check if student is 1st rank
        if s.rank == 1 then
            if flag1 == 0 then
                -- ngx.say("<h2 style='text-align:center;'>*************** TOPPER - ".."<span style='color:teal;'>".."1ST </span>".."***************</h2>")
                ngx.say("<h2 style= 'background-color: #153D8A; color: rgb(255, 255, 255); padding: 15px 20px; text-align: center; border-radius: 10px; font-family: Arial, sans-serif;box-shadow: 2px 2px 50px #aaa;'>" .."*************** TOPPER - &#129351 1ST ***************".."</h2>")
                ngx.say("<table border='1' cellpadding='8' style='margin:auto; border-collapse:collapse;'>")
                ngx.say("<tr><th>Name</th><th>Score</th><th>Rank</th><th>Status</th></tr>")
                flag1 = 1 ;
            end
            ngx.say("<tr><td>" .. s.name .. "</td><td style='color:grey;'>" .. s.score .. "</td><td>" .. s.rank .. "</td><td style='color:green;'>" .. s.status .. "</td></tr>")

        -- Check if student is 2nd rank
        elseif s.rank == 2 then
            if flag2 == 0 then
                ngx.say("</table>") --ending last loop table 
                -- ngx.say("<h2 style='text-align:center;'>" .. "*************** TOPPER - ".."<span style='color:darkgray;'>".."2ND </span>".."***************" .. "</h2>")
                ngx.say("<h2 style= 'background-color: #153D8A; color: rgb(255, 255, 255); padding: 15px 20px; text-align: center; border-radius: 10px; font-family: Arial, sans-serif;box-shadow: 2px 2px 50px #aaa;'>" .."*************** TOPPER - &#129352 2ND ***************".."</h2>")
                ngx.say("<table border='1' cellpadding='8' style='margin:auto; border-collapse:collapse;'>")
                ngx.say("<tr><th>Name</th><th>Score</th><th>Rank</th><th>Status</th></tr>")
                flag2 = 1 ;
            end
            ngx.say("<tr><td>" .. s.name .. "</td><td style='color:grey;'>" .. s.score .. "</td><td>" .. s.rank .. "</td><td style='color:green;'>" .. s.status .. "</td></tr>")

        -- Check if student is 3rd rank
        elseif s.rank == 3 then
            if flag3 == 0 then
                ngx.say("</table>")     --ending last loop table 
                -- ngx.say("<h2 style='text-align:center;'>" .. "*************** TOPPER -  ".."<span style='color:olive;'>".."3RD </span>".."***************" .. "</h2>")
                ngx.say("<h2 style= 'background-color: #153D8A; color: rgb(255, 255, 255); padding: 15px 20px; text-align: center; border-radius: 10px; font-family: Arial, sans-serif;box-shadow: 2px 2px 50px #aaa;'>" .."*************** TOPPER - &#129353 3RD ***************".."</h2>")
                ngx.say("<table border='1' cellpadding='8' style='margin:auto; border-collapse:collapse;'>")
                ngx.say("<tr><th>Name</th><th>Score</th><th>Rank</th><th>Status</th></tr>")
                flag3 = 1 ;
            end
            ngx.say("<tr><td>" .. s.name .. "</td><td style='color:grey;'>" .. s.score .. "</td><td>" .. s.rank .. "</td><td style='color:green;'>" .. s.status .. "</td></tr>")

        else
            ngx.say("</table>")               -- Close the last opened table
            break;                                                      -- Stop looping after top 3 ranks
        end
    end
    ngx.say("</body></html>")         -- Close HTML body and html
end
---------------------------------------------------------------------------------
---------------------------------------------------------------------------------
function ShowAverage()
    -- function to get the average of the marks
    local sum = 0                                                              -- Initialize sum to 0
    for _, s in ipairs(Rst) do                                                 -- Loop through each passed student in Rst
        sum = sum + s.score                                                    -- Accumulate the score of each student
    end
    local avg = sum / #Rst       
    ngx.say("<h2 style='text-align:center;'>" .. " Avrage of Passed Students = " .."<span style='color:Green;'>" .. string.format("%.2f", avg) .."</span></h2>")
    -- Calculate average by dividing total sum by count
    -- print( "\nAverage score of passed students = " .. COLOR_BRIGHT_BLUE .. string.format("%.2f", avg) .. COLOR_RESET )
end
---------------------------------------------------------------------------------
---------------------------------------------------------------------------------
function WriteFullReport()
    -- Function to write all the classified data into report file named - StudentReport.txt
    local file = io.open("E:/LUA/Output/StudentReport.txt", "w")                          -- Open file to write full report
    if not file then
        ngx.log(ngx.ERR, " Could not open StudentReport.txt for writing.") -- Error message if file not open
        return
    end

    file:write("*************** PASSED STUDENTS ***************\n")                -- Header for passed students
    for _, s in ipairs(Rst) do
        file:write(string.format("Name = %s | Score = %d | Rank = %d\n",           -- Write passed student info
            s.name, s.score, s.rank))
    end

    file:write("\n*************** FAILED STUDENTS ***************\n")              -- Header for failed students
    for _, s in ipairs(Fail) do
        file:write(string.format("Name = %s | Score = %d \n",s.name, s.score))     -- Write failed student info
    end

    file:write("\n*************** GRADE WISE LIST ***************\n")             -- Grade-wise section header

    file:write("\nGrade A:\n")                                                    -- Header for Grade A
    for _, s in ipairs(A) do
        file:write(string.format("Name = %s | Score = %d | Rank = %d\n", s.name, s.score, s.rank))  -- A grade students
    end

    file:write("\nGrade B:\n")                                                    -- Header for Grade B
    for _, s in ipairs(B) do
        file:write(string.format("Name = %s | Score = %d | Rank = %d\n", s.name, s.score, s.rank))  -- B grade students
    end

    file:write("\nGrade C:\n")                                                    -- Header for Grade C
    for _, s in ipairs(C) do
        file:write(string.format("Name = %s | Score = %d | Rank = %d\n", s.name, s.score, s.rank))  -- C grade students
    end

    flag1 = 0;                                                                    -- Flag for 1st rank
    flag2 = 0;                                                                    -- Flag for 2nd rank
    flag3 = 0;                                                                    -- Flag for 3rd rank

    for _, s in ipairs(Rst) do
        if s.rank == 1 then
            if flag1 == 0 then
                file:write("\n*************** TOPPER - 1ST ***************\n")     -- First rank topper header       
                flag1 = 1 ;
            end
            file:write(string.format("Topper = %s | Score = %d\n", s.name, s.score)) -- Write 1st ranker
        elseif s.rank == 2 then
            if flag2 == 0 then
                file:write("\n*************** TOPPER - 2ND ***************\n")     -- Second rank topper header
                flag2 = 1 ;
            end
            file:write(string.format("Topper = %s | Score = %d\n", s.name, s.score)) -- Write 2nd ranker
        elseif s.rank == 3 then
            if flag3 == 0 then
            file:write("\n*************** TOPPER - 3RD ***************\n")         -- Third rank topper header
            flag3 = 1 ;
            end
            file:write(string.format("Topper = %s | Score = %d\n", s.name, s.score)) -- Write 3rd ranker
        end
    end
    ------------------------------------------------------------------------
    local sum = 0                                                                 -- Sum variable for average calculation
    for _, s in ipairs(Rst) do
        sum = sum + s.score                                                       -- Accumulate scores of passed students
    end
    local avg = sum / #Rst                                                        -- Calculate average
    file:write("\n*************** AVERAGE ***************\n")                     -- Header for average section
    file:write(string.format("Average score of passed students = %.2f\n", avg))   -- Write average value

        -- Count percentages of passed and failed students
    local total = #Rst + #Fail
    if total == 0 then
        ngx.log(ngx.ERR, "No student data available.")
        return
    end

    local passPercent = (#Rst / total) * 100
    local failPercent = (#Fail / total) * 100

    file:write("\n*************** OVERALL RESULT SUMMARY ***************\n")
    file:write("\n=========================================\n")
    file:write("Total Students    = " .. total .. "\n")
    file:write("Passed Students   = " .. #Rst .. "\n")
    file:write("Failed Students   = " .. #Fail .. "\n")
    file:write("Pass Percentage   = " .. string.format("%.2f", passPercent) .. "%\n")
    file:write("Fail Percentage   = " .. string.format("%.2f", failPercent) .. "%\n")
    file:write("=========================================\n")
    
    file:close()          -- Close report file
    ngx.log(ngx.ERR, " All results written to StudentReport.txt.")

    ------------------------------------------------------------------------
    
    ngx.say("<html><head><title>" .. "Sudents Full Report" .. "</title></head><body style='font-family:Arial;'>")
    ngx.say("<h1 style='text-align:center;'>" .. "Sudents Full Report" .. "</h1>")

    render(Rst, "Passed Students &#9989 (full report)")
    render(Fail, "Failed Students &#10060 (full report)")

    render(A,"Grade A list")
    render(B,"Grade B list")
    render(C,"Grade C list")

    ShowTopper()
    ShowAverage()
    
    -- ✅ Display HTML output in browser for Result Summary
    ngx.header["Content-Type"] = "text/html"
    ngx.say("<html><head><title>Result Summary</title></head><body style='font-family:Arial;'>")
    ngx.say("<h2 style='text-align:center;'>Overall Result &#128202 Summary</h2>")
    ngx.say("<div style='width:50%;margin:auto;border:1px solid #444;padding:20px;border-radius:10px;'>")
    ngx.say("<p><strong>Total Students:</strong> " .. total .. "</p>")
    ngx.say("<p style='color:green;'><strong>Passed Students:</strong> " .. #Rst .. "</p>")
    ngx.say("<p style='color:red;'><strong>Failed Students:</strong> " .. #Fail .. "</p>")
    ngx.say("<p style='color:green;'><strong>Pass Percentage &#128200 :</strong> " .. string.format("%.2f", passPercent) .. "%</p>")
    ngx.say("<p style='color:red;'><strong>Fail Percentage &#128201 :</strong> " .. string.format("%.2f", failPercent) .. "%</p>")
    ngx.say("</div></body></html>")
    ------------------------------------------------------------------------
end
---------------------------------------------------------------------------------
---------------------------------------------------------------------------------
function ResultSummary()
    -- Count percentages of passed and failed students
    local total = #Rst + #Fail
    if total == 0 then
        ngx.log(ngx.ERR, "❌ No student data available.")
        return
    end

    local passPercent = (#Rst / total) * 100
    local failPercent = (#Fail / total) * 100

    -- ✅ Write summary to file
    local file = io.open("E:/LUA/Output/ResultSummary.txt", "w")
    if file then
        file:write("*************** OVERALL RESULT SUMMARY ***************\n")
        file:write("=========================================\n")
        file:write("Total Students    = " .. total .. "\n")
        file:write("Passed Students   = " .. #Rst .. "\n")
        file:write("Failed Students   = " .. #Fail .. "\n")
        file:write("Pass Percentage   = " .. string.format("%.2f", passPercent) .. "%\n")
        file:write("Fail Percentage   = " .. string.format("%.2f", failPercent) .. "%\n")
        file:write("=========================================\n")
        file:close()
    else
        ngx.log(ngx.ERR, "❌ Failed to open ResultSummary.txt")
    end

    -- ✅ Display HTML output in browser
    ngx.header["Content-Type"] = "text/html"
    ngx.say("<html><head><title>Result Summary</title></head><body style='font-family:Arial;'>")
    ngx.say("<h2 style='text-align:center;'>Overall Result &#128202 Summary</h2>")
    ngx.say("<div style='width:50%;margin:auto;border:1px solid #444;padding:20px;border-radius:10px;'>")
    ngx.say("<p><strong>Total Students:</strong> " .. total .. "</p>")
    ngx.say("<p style='color:green;'><strong>Passed Students:</strong> " .. #Rst .. "</p>")
    ngx.say("<p style='color:red;'><strong>Failed Students:</strong> " .. #Fail .. "</p>")
    ngx.say("<p style='color:green;'><strong>Pass Percentage &#128200 :</strong> " .. string.format("%.2f", passPercent) .. "%</p>")
    ngx.say("<p style='color:red;'><strong>Fail Percentage &#128201 :</strong> " .. string.format("%.2f", failPercent) .. "%</p>")
    ngx.say("</div></body></html>")
end
---------------------------------------------------------------------------------
---------------------------------------------------------------------------------
-- function SearchByRank(input)
--     -- To search students based on rank and display on webpage
--     ngx.header["Content-Type"] = "text/html"
--     ngx.say("<html><head><title>Search by Rank</title></head><body style='font-family:Arial; text-align:center;'>")

--     if input then
--         local found = false

--         -- First, loop to check if any match exists
--         for _, s in ipairs(Rst) do
--             if s.rank == input then
--                 found = true
--                 break
--             end
--         end

--         if found then
--             ngx.say("<h3>Students with Rank: " .. input .. "</h3>")
--             ngx.say("<table border='1' cellpadding='8' style='margin:auto; border-collapse:collapse;'>")
--             ngx.say("<tr><th>Rank</th><th>Name</th><th>Score</th></tr>")
--             for _, s in ipairs(Rst) do
--                 if s.rank == input then
--                     ngx.say("<tr><td>" .. s.rank .."</td><td>".. s.name .. "</td><td>" .. s.score .."</td></tr>")
--                 end
--             end
--             ngx.say("</table>")
--         else
--             ngx.say("<p style='color:red;'>No student found with Rank: " .. input .. "</p>")
--         end
--     end
--     ngx.say("</body></html>")
-- end
---------------------------------------------------------------------------------
---------------------------------------------------------------------------------
function SearchByRank(input)
    -- To search students based on rank and display on webpage
    ngx.header["Content-Type"] = "text/html"
    ngx.say("<html><head><title>Search by Rank</title></head>")
    ngx.say("<body style='font-family:Arial; text-align:center;'>")

    if input and tonumber(input) then                                   -- Check if input is valid and numeric
        input = tonumber(input)                                         -- Convert input to number
        if #Rst >= input then                                           -- Only proceed if input rank is within range
            local found = false                                         -- Flag to track if student found
            ngx.say("<h3>Students with Rank: " .. input .. "</h3>")
            ngx.say("<table border='1' cellpadding='8' style='margin:auto; border-collapse:collapse;'>")
            ngx.say("<tr><th>Name</th><th>Score</th><th>Status</th><th>Rank</th></tr>")

            for _, s in ipairs(Rst) do
                if s.rank == input then
                    found = true
                    ngx.say("<tr><td>" .. s.name .. "</td><td style='color:grey;'>" .. s.score .. "</td><td style='color:green;'>" .. s.status .. "</td><td>" .. s.rank .. "</td></tr>")
                end
            end

            ngx.say("</table>")

            if not found then
                ngx.say("<p style='color:red;'>❌ No student found with Rank: " .. input .. "</p>")
            end
        else
            ngx.say("<p style='color:red;'>❌ No student found with Rank: " .. input .. "</p>")
        end
    else
        -- ngx.say("<p style='color:red;'>❌ Invalid or missing rank input.</p>")
    end
    ngx.say("</body></html>")
end
---------------------------------------------------------------------------------
---------------------------------------------------------------------------------
-- --- Marksheet Generator
function GenerateMarksheet(name)
    -- Generate and display marksheet based on student name
    ngx.header["Content-Type"] = "text/html"
    ngx.say("<html><head><title>Marksheet</title></head><body style='font-family:Arial;'>")

    local found = false
    name = name:lower()

    for _, s in ipairs(Rst) do
        if s.name:lower() == name then
            found = true
            local file = io.open("E:/LUA/Output/Marksheets/"..s.name.."_marksheet.txt", "w")
            file:write("----- MARKSHEET -----\n")
            file:write("Name: " .. s.name .. "\n")
            file:write("Score: " .. s.score .. "\n")
            file:write("Status: " .. s.status .. "\n")
            file:write("Rank: " .. s.rank .. "\n")
            file:write("--------------------")
            file:close()

            ngx.say("<h3 style='text-align:center;'>Marksheet for: " .. s.name .. "</h3>")
            ngx.say("<table border='1' cellpadding='8' style='margin:auto; border-collapse:collapse;'>")
            ngx.say("<tr><th>Name</th><th>Score</th><th>Status</th><th>Rank</th></tr>")
            ngx.say("<tr><td>" .. s.name .. "</td><td style='color:grey;'>" .. s.score .. "</td><td style='color:green;'>" .. s.status .. "</td><td>" .. s.rank .. "</td></tr>")
            ngx.say("</table>")
            ngx.say("</body></html>")
            return
        end
    end

    for _, s in ipairs(Fail) do
        if s.name:lower() == name then
            found = true
            local file = io.open("E:/LUA/Output/Marksheets/"..s.name.."_marksheet.txt", "w")
            file:write("----- MARKSHEET -----\n")
            file:write("Name: " .. s.name .. "\n")
            file:write("Score: " .. s.score .. "\n")
            file:write("Status: " .. s.status .. "\n")
            file:write("--------------------")
            file:close()

            ngx.say("<h3 style='text-align:center;'>Marksheet for: " .. s.name .. "</h3>")
            ngx.say("<table border='1' cellpadding='8' style='margin:auto; border-collapse:collapse;'>")
            ngx.say("<tr><th>Name</th><th>Score</th><th>Status</th></tr>")
            ngx.say("<tr><td>" .. s.name .. "</td><td style='color:grey;'>" .. s.score .. "</td><td style='color:red;'>" .. s.status .. "</td></tr>")
            ngx.say("</table>")
            ngx.say("</body></html>")
            return
        end
    end

    -- If not found
    ngx.say("<p style='color:red; text-align:center;'>No student found with name: " .. name .. "</p>")
    ngx.say("</body></html>")
end
---------------------------------------------------------------------------------
---------------------------------------------------------------------------------
function LoadCSV(filename)
    -- to read student data from CSV files
    local data = {}                                                              -- Table to store loaded student data
    local file = io.open(filename, "r")                                          -- Open the file in read mode
    if not file then
        -- print("❌ Failed to open file: " .. filename)                            --Print error if file can't be opened
        return data                                                              -- Return empty table
    end

    local header = true                                                          -- Flag to skip header line
    for line in file:lines() do                                                  -- Read file line-by-line
        if header then
            header = false -- skip the header row                                -- Skip the first line (column titles)
        else
            local name, score = line:match("([^,]+),([^,]+)")                    -- Parse CSV fields by splitting at comma
            if name and score then
                table.insert(data, { name = name, score = tonumber(score) })     -- Insert parsed record into table
            end
        end
    end

    file:close()                                                                 -- Close the file
    return data                                                                  -- Return the populated table
end
---------------------------------------------------------------------------------
---------------------------------------------------------------------------------
function Show_review_Page()
    ngx.say([[
        <html>
        <head>
            <title>Star Feedback</title>
        </head>
        <body style="display: flex; justify-content: center; align-items: center; height: 100vh; background-color: #A5CCD7;">
            <form method="POST" action="/submit_feedback" style="text-align: center; padding: 30px; border: 1px solid #ccc; border-radius: 10px; background-color: #ffffff; box-shadow: 0 0 10px rgba(0,0,0,0.1);">
                <h3>&#11088; Rate your Experience:</h3>

                <input type="text" name="name" placeholder="Your Name" required style="margin-bottom: 10px; padding: 5px; width: 80%;"><br/>

                <div style="margin: 10px 0;">
                    <label><input type="radio" name="rating" value="1"> &#11088;</label>
                    <label><input type="radio" name="rating" value="2"> &#11088;&#11088;</label>
                    <label><input type="radio" name="rating" value="3"> &#11088;&#11088;&#11088;</label>
                    <label><input type="radio" name="rating" value="4"> &#11088;&#11088;&#11088;&#11088;</label>
                    <label><input type="radio" name="rating" value="5"> &#11088;&#11088;&#11088;&#11088;&#11088;</label>
                </div>

                <textarea name="comment" rows="4" cols="50" placeholder="Any comments..." style="margin-top: 10px;"></textarea>

                <br/><br/>
                <button type="submit">Submit Feedback</button>
            </form>
        </body>
        </html>
    ]])
ngx.say([[
<!DOCTYPE html>
<html>
<head>
    <title>View Reviews</title>
    <style>
        body {
            background-color: #A5CCD7;
            font-family: Arial, sans-serif;
            text-align: center;
            padding-top: 50px;
        }
        button {
            padding: 15px 27px;
            font-size: 16px;
            margin: 15px;
            background-color: #153D8A;
            font-weight: bold;
            color: white;
            border: rgba(0, 0, 0, 0);
            border-radius: 25px;
            cursor: pointer;
            box-shadow: 2px 2px 20px #283a29;
        }
        button:hover {
            background-color: #113fbe;
        }
    </style>
</head>
<body>
    <button onclick="window.location.href='/ViewReviews'">&#128221; View Reviews</button>
</body>
</html>
]])
    ngx.say([[
        <html>
        <head><title>Done</title></head>
        <body style="text-align:center; font-family:sans-serif;">
            <a href="/" style='
                text-decoration:none;
                padding: 15px 27px;
                color: white;
                background-color: #153D8A;;
                border: rgba(0, 0, 0, 0);
                border-radius: 25px;
                font-weight: bold;
                cursor: pointer;
                box-shadow: 2px 2px 20px #283a29;  
                display: inline-block;
            '> Back to Home </a>
        </body>
        </html>
    ]])
end
---------------------------------------------------------------------------------
---------------------------------------------------------------------------------
-- function Save_review()
--     ngx.req.read_body()
--     local args = ngx.req.get_post_args()

--     local name = args["name"] or "Anonymous"
--     local rating = args["rating"] or "N/A"
--     local comment = args["comment"] or "No comment"

--     local file = io.open("E:/LUA/Output/Review/reviews.txt", "a")
--     if file then
--         file:write("Name: " .. name .. "\n")
--         file:write("Rating: " .. rating .. " stars\n")
--         file:write("Comment: " .. comment .. "\n")
--         file:write("------------------------------\n")
--         file:close()
--     else
--         ngx.say("Error: Could not open file to save review.")
--         return
--     end

--     ngx.say([[
--         <html>
--         <head><title>Thank You</title></head>
--         <body style="text-align: center; background-color: #DFF0D8; font-family: Arial; padding-top: 50px;">
--             <h2>Thank you for your feedback!</h2>
--             <button onclick="window.location.href='/Review'">Back to Review Page</button>
--         </body>
--         </html>
--     ]])
-- end
function Save_review()
    ngx.req.read_body()
    local args = ngx.req.get_post_args()

    local name = args["name"] or "Anonymous"
    local rating = args["rating"] or "N/A"
    local comment = args["comment"] or "No comment"

    local datetime = os.date("%Y-%m-%d %H:%M:%S")  -- Get current date and time

    local file = io.open("E:/LUA/Output/Review/reviews.txt", "a")
    if file then
        file:write("DateTime: " .. datetime .. "\n")  -- Write timestamp
        file:write("Name: " .. name .. "\n")
        file:write("Rating: " .. rating .. " stars\n")
        file:write("Comment: " .. comment .. "\n")
        file:write("------------------------------\n")
        file:close()
    else
        ngx.say("Error: Could not open file to save review.")
        return
    end

    ngx.say([[
        <html>
        <head><title>Thank You</title></head>
        <body style="text-align: center; background-color: #A5CCD7; font-family: Arial; padding-top: 50px;color: #153D8A ;">
            <h2>Thank you for your feedback!</h2>
            <button onclick="window.location.href='/Review'">Back to Review Page</button>
        </body>
        </html>
    ]])
end

---------------------------------------------------------------------------------
---------------------------------------------------------------------------------
function Show_all_reviews()
    local file = io.open("E:/LUA/Output/Review/reviews.txt", "r")
    if not file then
        ngx.say("<h3>No reviews found.</h3>")
        return
    end

    local content = file:read("*a")
    file:close()

    ngx.say([[
        <html>
        <head>
            <title>All Reviews</title>
            <style>
                body {
                    background-color: #A5CCD7;
                    font-family: Arial, sans-serif;
                    color: white;
                    padding: 20px;
                }
                .review-box {
                    background-color: white;
                    color: #333;
                    padding: 20px;
                    border-radius: 10px;
                    box-shadow: 2px 2px 10px rgba(0,0,0,0.2);
                    white-space: pre-wrap;
                    font-size: 16px;
                    font-weight:bold;
                    margin-bottom: 20px;
                }
                h2 {
                    text-align: center;
                    background-color: #00000062;
                    color: rgb(258, 258, 258);
                    padding: 15px 20px;
                    border-radius: 10px;
                    box-shadow: 0px 4px 10px rgba(0, 0, 0, 0.2);
                }
                .back-btn {
                    padding: 15px 27px;
                    font-size: 16px;
                    margin: 15px;
                    background-color: #153D8A ;
                    font-weight:bold;
                    color: white;
                    border: rgba(0, 0, 0, 0);
                    border-radius: 25px;
                    cursor: pointer;
                    box-shadow: 2px 2px 20px #283a29; 
                }
                .back-btn:hover {
                    background-color: #113fbe;
                }
                .center {
                    text-align: center;
                }
            </style>
        </head>
        <body>
            <h2>All Submitted Reviews</h2>
            <div class="review-box">]]
            .. content ..
    [[</div>
            <div class="center">
                <button class="back-btn" onclick="window.location.href='/Review'">Back to Review</button>
            </div>
        </body>
        </html>
    ]])
end

-- function Show_allStart_reviews()
--     local file = io.open("E:/LUA/Output/Review/reviews.txt", "r")
--     if not file then
--         ngx.say("<h3>No reviews found.</h3>")
--         return
--     end

--     local content = file:read("*a")
--     file:close()

--     local reviews = {}
--     for block in content:gmatch("(.-)%-+%s*\n") do
--         local name = block:match("Name:%s*(.-)\n") or "Unknown"
--         local rating = block:match("Rating:%s*(%d)%s*stars") or "N/A"
--         local comment = block:match("Comment:%s*(.-)\n") or ""

--         local stars = string.rep("&#11088;", tonumber(rating) or 0)
--         table.insert(reviews, string.format(
--             [[
--                 <div style="background-color: #fff; margin: 15px auto; padding: 15px; border-radius: 8px; width: 80%%; box-shadow: 1px 1px 10px rgba(0,0,0,0.1);">
--                     <strong>Name:</strong> %s<br>
--                     <strong>Rating:</strong> %s<br>
--                     <strong>Comment:</strong> %s
--                 </div>
--             ]], name, stars, comment))
--     end

--     if #reviews == 0 then
--         ngx.say("<h4>No valid reviews found.</h4>")
--         return
--     end

--     ngx.say([[
--         <html>
--         <head>
--             <title>All Reviews</title>
--         </head>
--         <body style="background-color: #A5CCD7; font-family: Arial; padding: 30px;">
--             <h2 style="text-align: center; 
--                     background-color: #00000062;
--                     color: rgb(258, 258, 258);
--                     padding: 15px 20px;
--                     border-radius: 10px;
--                     box-shadow: 0px 4px 10px rgba(0, 0, 0, 0.2);
--                     ">&#11088; All Submitted Reviews &#11088;</h2>
--     ]] .. table.concat(reviews, "\n") .. [[
--             <div style="text-align: center; margin-top: 20px;">
--                 <button onclick="window.location.href='/Review'" 
--                 style="padding: 15px 27px;
--                     font-size: 16px;
--                     margin: 15px;
--                     background-color: #153D8A ;
--                     font-weight:bold;
--                     color: white;
--                     border: rgba(0, 0, 0, 0);
--                     border-radius: 25px;
--                     cursor: pointer;
--                     box-shadow: 2px 2px 20px #283a29; 
--                     cursor: pointer;
--                     ">Back</button>
--             </div>
--         </body>
--         </html>
--     ]])
-- end
function Show_allStart_reviews()
    local file = io.open("E:/LUA/Output/Review/reviews.txt", "r")
    if not file then
        ngx.say("<h3>No reviews found.</h3>")
        return
    end

    local content = file:read("*a")
    file:close()

    local reviews = {}
    local total_rating = 0               -- To calculate average
    local review_count = 0               -- Count of valid reviews

    for block in content:gmatch("(.-)%-+%s*\n") do
        local datetime = block:match("DateTime:%s*(.-)\n") or "Unknown"
        local name = block:match("Name:%s*(.-)\n") or "Unknown"
        local rating = block:match("Rating:%s*(%d)%s*stars") or "N/A"
        local comment = block:match("Comment:%s*(.-)\n") or ""

        rating = tonumber(rating)
        if rating then
            local stars = string.rep("&#11088;", rating)
            table.insert(reviews, string.format(
                [[
                    <div style="background-color: #fff; margin: 15px auto; padding: 15px; border-radius: 8px; width: 50%%; box-shadow: 1px 1px 10px rgba(0,0,0,0.1);">
                        <strong>DateTime:</strong> %s<br>
                        <strong>Name:</strong> %s<br>
                        <strong>Rating:</strong> %s<br>
                        <strong>Comment:</strong> %s
                    </div>
                ]], datetime, name, stars, comment))
            total_rating = total_rating + rating
            review_count = review_count + 1
        end
    end

    if #reviews == 0 then
        ngx.say("<h4>No valid reviews found.</h4>")
        return
    end

    -- Calculate average rating and build star display
    local average = total_rating / review_count
    local full_stars = math.floor(average)
    local avg_stars_html = string.rep("&#11088;", full_stars)

    ngx.say([[
        <html>
        <head>
            <title>All Reviews</title>
        </head>
        <body style="background-color: #A5CCD7; font-family: Arial; padding: 30px;">
            <h2 style="text-align: center; 
                    background-color: #00000062;
                    color: rgb(258, 258, 258);
                    padding: 15px 20px;
                    border-radius: 10px;
                    box-shadow: 0px 4px 10px rgba(0, 0, 0, 0.2);
                    ">&#11088;  All Submitted Reviews &#11088;</h2>
            <h2 style="text-align: center; color: #153D8A;">
                Average Rating: ]] .. avg_stars_html .. [[ (]] .. string.format("%.1f", average) .. [[ out of 5)
            </h2>
    ]] .. table.concat(reviews, "\n") .. [[
            <div style="text-align: center; margin-top: 20px;">
                <button onclick="window.location.href='/Review'" 
                style="padding: 15px 27px;
                    font-size: 16px;
                    margin: 15px;
                    background-color: #153D8A ;
                    font-weight:bold;
                    color: white;
                    border: rgba(0, 0, 0, 0);
                    border-radius: 25px;
                    cursor: pointer;
                    box-shadow: 2px 2px 20px #283a29; 
                    cursor: pointer;
                    ">Back to Review</button>
            </div>
        </body>
        </html>
    ]])
end


---------------------------------------------------------------------------------
---------------------------------------------------------------------------------
function GetInformation()
    local html = [[
        <div class="company-info" style="padding: 20px; background: #f0f0f0; border-radius: 10px;">
            <h2>Company Information</h2>
            <p><strong>Name:</strong> SmartTech Solutions Pvt. Ltd.</p>
            <p><strong>Address:</strong> 123 Innovation Park, Tech Street, Bangalore - 560001, India</p>
            <p><strong>Email:</strong> support@smarttechsolutions.in</p>
            <p><strong>Phone:</strong> +91-9876543210</p>
            <p><strong>GST No.:</strong> 29ABCDE1234F1Z5</p>
            <p><strong>Website:</strong> www.smarttechsolutions.in</p>
            <p><strong>Bank:</strong> HDFC Bank</p>
            <p><strong>Account Number:</strong> 123456789012</p>
            <p><strong>IFSC:</strong> HDFC0000123</p>
            <p><strong>UPI:</strong> smarttech@hdfcbank</p>
            <p><strong>Amount Due:</strong> ₹12,500</p>
        </div>
    ]]
    return html
end
---------------------------------------------------------------------------------
---------------------------------------------------------------------------------
function GetInformationHTML()
    ngx.header["Content-Type"] = "text/html"
    ngx.say("<html><head><title>" .. "&#128712;  Information " .. "</title></head><body style='font-family:Arial;'>")
	ngx.say("<h2 style= 'background-color: #153D8A; color: rgb(255, 255, 255); padding: 10px 20px; text-align: center; border-radius: 10px; font-family: Arial, sans-serif;box-shadow: 2px 2px 50px #aaa;'>"..  "&#128712;  Information "  .."</h2>")    

    return [[
    <html>
    <head>
    <style>
        body {
            background-color: #A5CCD7;
            font-family: Arial, sans-serif;
            color: white;
            padding: 10px;
        }

        .info-container {
            background-color: #00000062;
            border-radius: 15px;
            padding: 25px 40px;
            box-shadow: 0 8px 20px rgba(0, 0, 0, 0.2);
            max-width: 700px;
            margin: 10px auto;
        }

        h2 {
            text-align: center;
            color: #113fbe;
            margin-bottom: 30px;
        }

        .info-item {
            margin: 12px 0;
            font-size: 17px;
        }

        .label {
            color: #283a29;
            font-weight: bold;
            margin-right: 10px;
        }
    </style>
    </head>
    <body>
            <div class="info-item" style="font-style: italic; font-size: 18px; font-weight:bold; text-align:center; color:#153D8A;">
            " The True Measure."
            </div>
        <div class="info-container">
            <hr style="border: 2px solid ;">
            <h2 style='background-color: #153D8A; color: rgb(255, 255, 255); padding: 10px 20px; text-align: center; border-radius: 10px; font-family: Arial, sans-serif; '>&#127970; Company Information &#127970;</h2>
            <hr style="border: 2px solid ;">

            <div class="info-item"><span class="label">&#127970; Company:</span> Minebea Intec Pvt. Ltd.</div>
            <div class="info-item"><span class="label">&#128205; Address:</span> No. 26D, 2nd Phase, KIADB Industrial Area, Peenya, Bengaluru, Karnataka 560058, India</div>
            <div class="info-item"><span class="label">&#128231; Email:</span> support@minebea-intec.com</div>
            <div class="info-item"><span class="label">&#128222; Phone:</span> +91-9876543210</div>
            <div class="info-item"><span class="label">&#128221; GST No.:</span> 29ABCDE1234F1Z5</div>
            <span class="label">&#127760; Website:</span> <a href="https://www.minebea-intec.com/en/?r=1" target="_blank" style="color:white; text-decoration: underline;">www.minebea-intec.com/en/</a>
            
            <hr style="border: 2px solid ;">
            <h2 style='background-color: #153D8A; color: rgb(255, 255, 255); padding: 10px 20px; text-align: center; border-radius: 10px; font-family: Arial, sans-serif; '>&#128187; Developer Profile &#128187;</h2>
            <hr style="border: 2px solid ;">

            <div class="info-item"><span class="label">&#128268 Powered By :</span> Niraj Siroya </div>
            <div class="info-item"><span class="label">&#128231; Email:</span> Niraj.Siroya@minebea-intec.com</div>
            <div class="info-item"><span class="label">&#128188; Designation:</span> Software Engineer - R&D</div>
                                
            <hr style="border: 2px solid ;">
            <h2 style='background-color: #153D8A; color: rgb(255, 255, 255); padding: 10px 20px; text-align: center; border-radius: 10px; font-family: Arial, sans-serif;'>&#128179; Bank Details &#128179;</h2>
            <hr style="border: 2px solid ;">

            <div class="info-item"><span class="label">&#127974; Bank:</span> HDFC Bank</div>
            <div class="info-item"><span class="label">&#128290; Account No.:</span> 123456789012</div>
            <div class="info-item"><span class="label">&#127937; IFSC:</span> HDFC0000123</div>
            <div class="info-item"><span class="label">&#128241; UPI:</span> minebeaintec@hdfcbank</div>
            <div class="info-item"><span class="label">&#128176; Amount Due:</span> &#8377;12,500</div>

            <hr style="border: 2px solid ;">
            <h2 style='background-color: #153D8A; color: rgb(255, 255, 255); padding: 10px 20px; text-align: center; border-radius: 10px; font-family: Arial, sans-serif;'>&#128205; Company Location &#128205;</h2>
            <hr style="border: 2px solid ;">
            <iframe src="https://www.google.com/maps/embed?pb=!1m18!1m12!1m3!1d971.7837168676791!2d77.50972027435874!3d13.027082357972287!2m3!1f0!2f0!3f0!3m2!1i1024!2i768!4f13.1!3m3!1m2!1s0x3bae3ce6c94567d7%3A0xfd4945fcb8269799!2sMinebea%20Intec%20India%20Pvt.%20Ltd.!5e0!3m2!1sen!2sin!4v1753705432195!5m2!1sen!2sin"
                width="100%" 
                height="350" 
                style="border:0; border-radius:10px;" 
                allowfullscreen="" 
                loading="lazy" 
                referrerpolicy="no-referrer-when-downgrade">
            </iframe>

            <hr style="border: 2px solid ;">

        </div>    
    </body>
        <img src="/images/Company_logo.png" alt="Company Logo" style="position: absolute; top: 15px; left: 15px; width: 150px;">

        
    </html>
    ]]
end

---------------------------------------------------------------------------------
---------------------------------------------------------------------------------
-- local students = {
--     { name = "DEEP", score = 99 },
--     { name = "VINOD", score = 36 },
--     { name = "JAMES", score = 23 },
--     { name = "PARAS", score = 96 },
--     { name = "MEGHA", score = 96 },
--     { name = "Raveendra", score = 35 },
--     { name = "ASHWINI", score = 92 },
--     { name = "ROCKY", score = 88 },
--     { name = "TAKSHIL", score = 86 },
--     { name = "YAGNIK", score = 68 },
--     { name = "JEENAY", score = 66 },
--     { name = "SAMARTH", score = 62 },
--     { name = "SHAYM", score = 59 },
--     { name = "TANMAY", score = 45 },
--     { name = "ARJUN", score = 45 },
--     { name = "MEENA", score = 88 },
--     { name = "ALI", score = 25 },
--     { name = "KIRAN", score = 36 },
--     { name = "ASHA", score = 85 },
--     { name = "JOHN", score = 72 },
--     { name = "KAUSHIL", score = 72 },
--     { name = "Ankit", score = 92 },
--     { name = "Bhavna", score = 67 },
--     { name = "Chirag", score = 83 },
--     { name = "Deepa", score = 45 },
--     { name = "Eshan", score = 76 },
--     { name = "Farah", score = 38 },
--     { name = "Gaurav", score = 59 },
--     { name = "Heena", score = 94 },
--     { name = "Imran", score = 61 },
--     { name = "Juhi", score = 29 },
--     { name = "Kunal", score = 88 },
--     { name = "Latika", score = 72 },
--     { name = "Manav", score = 51 },
--     { name = "Neha", score = 99 },
--     { name = "Omkar", score = 36 },
--     { name = "Palak", score = 79 },
--     { name = "Rakesh", score = 65 },
--     { name = "Sakshi", score = 91 },
--     { name = "Tarun", score = 84 },
--     { name = "Usha", score = 43 },
-- }
---------------------------------------------------------------------------------
---------------------------------------------------------------------------------
-- Sample data Reading from system stored file
local students = LoadCSV("E:/LUA/Output/students.csv")        -- Load students from external CSV file
---------------------------------------------------------------------------------
---------------------------------------------------------------------------------
function msleep(n)
    os.execute("ping -n " .. tonumber(n/1000 + 1) .. " localhost >nul")
end
---------------------------------------------------------------------------------
---------------------------------------------------------------------------------
function GenerateAllMarksheet()
    -- function to generate marksheets for all the students from class

    ngx.say([[
    <div style="font-size: 24px; text-align:center; font-weight: bold; color: blue; margin-top: 20px;">
        Generating marksheets... Please wait.....
    </div>
    <div id="countdown" style="text-align:center; font-size: 40px; color: red; margin-top: 10px;"></div>

    <script>
        var seconds = 10;
        var countdownElement = document.getElementById("countdown");

        function updateCountdown() {
            countdownElement.innerText = seconds;
            if (seconds > 0) {
                seconds--;
                setTimeout(updateCountdown, 1000);  // 1 second delay
            } else {
                countdownElement.innerText = "All marksheets generated successfully!";
                countdownElement.style.color = "green";
                countdownElement.style.fontSize = "28px";
            }
        }

        updateCountdown();  // Start the countdown
    </script>
    ]])
    ngx.say([[
        <html>
        <head><title>Done</title></head>
        <body style="text-align:center; font-family:sans-serif;">
            <a href="/" style='
                text-decoration:none;
                padding: 10px 20px;
                color: white;
                background-color: #153D8A;;
                border: rgba(0, 0, 0, 0);
                border-radius: 20px;
                cursor: pointer;
                box-shadow: 2px 2px 20px #283a29;  
                display: inline-block;
                margin-top: 20px;
            '>Back to Home</a>
        </body>
        </html>
    ]])

    ngx.flush()  -- send this response immediately    

    for _, s in ipairs(Rst) do                                                   -- Search in passed students
            local file = io.open("E:/LUA/Output/Marksheets/"..s.name .."_marksheet.txt", "w")       -- Open output file for writing
            local datetime = os.date("%d-%m-%Y %H:%M:%S")   -- Get current date and time
        
            file:write("----- MARKSHEET -----\n")                                 -- Write marksheet header
            file:write("Name: " .. s.name .. "\n")                                -- Write name to file
            file:write("Score: " .. s.score .. "\n")                              -- Write score to file
            file:write("Status: " .. s.status .. "\n")                            -- Write status to file
            file:write("Rank: " .. s.rank .. "\n")                                -- Write rank to file
            file:write("Generated on: " .. datetime .. "\n")
            file:write("--------------------")                                    -- Separator line
            file:close()
            -- ngx.say("<p>" .. s.name .. "_marksheet.txt</p>")
            msleep(50)  -- Close the file
        end
    msleep(50)  
    for _, s in ipairs(Fail) do                                                  -- Search in failed student
            local file = io.open("E:/LUA/Output/Marksheets/"..s.name .."_marksheet.txt", "w")         -- Open output file
            local datetime = os.date("%d-%m-%Y %H:%M:%S")   -- Get current date and time
            
            file:write("----- MARKSHEET -----\n")                                 -- Header
            file:write("Name: " .. s.name .. "\n")                                -- Write name
            file:write("Score: " .. s.score .. "\n")                              -- Write score
            file:write("Status: " .. s.status .. "\n")                            -- Write status
            file:write("Generated on: " .. datetime .. "\n")
            file:write("--------------------")                                    -- Separator
            file:close() 
            -- ngx.say("<p>" .. s.name .. "_marksheet.txt</p>")
            msleep(50)  -- Close file 
    end
end

---------------------------------------------------------------------------------
---------------------------------------------------------------------------------
-- Initial processing
StudentDataSort(students)   -- Sort students into Passed (Rst) and Failed (Fail) tables
AssignRanks()               -- Assign ranks to passed students based on descending score
GradeDivision()             -- Divide passed students into Grade A, B, C groups
---------------------------------------------------------------------------------
---------------------------------------------------------------------------------
local backButton = [[
    <div style="text-align: center; margin-top: 30px;">
        <a href='/' style='
            text-decoration:none;
            padding: 12px 24px;
            font-size: 16px;
            background-color: #153D8A;
            color: white;
            border: none;
            border-radius: 20px;
            cursor: pointer;
            box-shadow: 2px 2px 20px #283a29;
            font-weight:bold;
        '>Back to Home</a>
    </div>
]]

---------------------------------------------------------------------------------
---------------------------------------------------------------------------------
local method = ngx.req.get_method()

-- Main for get the output 
if method == "GET" and uri == "/Review" then
    Show_review_Page()
    -- ngx.say(backButton)
----------------------------------------------------------------------------
elseif method == "POST" and uri == "/submit_feedback" then
    Save_review()
----------------------------------------------------------------------------
elseif uri == "/ViewReviews" then
    -- Show_all_reviews()
    Show_allStart_reviews()
----------------------------------------------------------------------------
elseif uri == "/students" then
    render(students, "All &#127891 Students")
    ngx.say(backButton)
----------------------------------------------------------------------------
elseif uri == "/passed" then
    WritePassedToFile()
    render(Rst, "Passed &#9989 Students (Saved to file)")
    ngx.say(backButton)
----------------------------------------------------------------------------
elseif uri == "/failed" then
    WriteFailedToFile()
    render(Fail, "Failed &#10060 Students (Saved to file)")  
    ngx.say(backButton)
----------------------------------------------------------------------------
elseif uri == "/Grades" then
    ShowGrades()
    render(A,"Grade A list")
    render(B,"Grade B list")
    render(C,"Grade C list")
    ngx.say(backButton)
----------------------------------------------------------------------------
elseif uri == "/toppers" then
    ShowTopper()
    ngx.say(backButton)
----------------------------------------------------------------------------
elseif uri == "/ShowAverage" then
    ShowAverage()
    ngx.say(backButton)
----------------------------------------------------------------------------
elseif uri == "/report" or uri == "/report/" then
    WriteFullReport()
    ngx.header["Content-Type"] = "text/html"
    ngx.say(backButton)
----------------------------------------------------------------------------
elseif uri == "/ResultSummary" then
    ResultSummary()
    ngx.say(backButton)
---------------------------------------------------------------------------
elseif uri == "/SearchByRank" then
    ngx.req.read_body()
    local args = ngx.req.get_post_args()
    local input = tonumber(args.rank)

    ngx.say([[<html><head><title>Search by Rank</title></head>
    <body style='font-family:Arial; text-align:center;'>
    <h2>Search Student by &#128214 Rank</h2>
    <form action="/SearchByRank" method="post">
        Enter Rank: <input type="text" name="rank" />
        <input type="submit" value="Search" />
    </form>]])
    SearchByRank(input)
    ngx.say(backButton)
----------------------------------------------------------------------------
elseif uri == "/GenerateMarksheet" then
    ngx.header["Content-Type"] = "text/html"

    ngx.say([[<html>
    <head><title>Generate Marksheet</title></head>
    <body style="font-family:Arial; text-align:center;">
        <h2>Generate &#128221 Marksheet by Student Name</h2>
        <form method="post">
            Enter Student Name: <input type="text" name="studentname" />
            <input type="submit" value="Generate" />
        </form>]])

    if ngx.req.get_method() == "POST" then
        ngx.req.read_body()
        local args = ngx.req.get_post_args()
        local name = args.studentname

        if name and name:match("%S") then
            GenerateMarksheet(name)
        else
            ngx.say("<p style='color:red;'>Invalid or empty name input.</p>")
        end
    end
    ngx.say(backButton)
----------------------------------------------------------------------------
elseif uri == "/GenerateAllMarksheet" then
    GenerateAllMarksheet()
        -- msleep(7000)
    -- ngx.header["Content-Type"] = "text/html"
    -- ngx.say("<html><body style='font-family:Arial; text-align:center;'><h2 style=color:green;>&#10003; All Student Marksheet generated successfully!</h2></body></html>")
----------------------------------------------------------------------------
elseif uri == "/GetInfo" then
    --  local info = GetInformation()
    local info = GetInformationHTML()    -- get the HTML string
    ngx.say(info)   
    ngx.say(backButton)
----------------------------------------------------------------------------
else
    ngx.say("Invalid route.")
end
----------------------------------------------------------------------------

-- -- -- Main for get the output and call the callback functions 
-- local method = ngx.req.get_method()
-- -- Main for get the output 
-- if uri == "/students" then
--     render(students, "All &#127891 Students")
-- ----------------------------------------------------------------------------
-- elseif uri == "/passed" then
--     WritePassedToFile()
--     render(Rst, "Passed &#9989 Students (Saved to file)")
-- ----------------------------------------------------------------------------
-- elseif uri == "/failed" then
--     WriteFailedToFile()
--     render(Fail, "Failed &#10060 Students (Saved to file)")
-- ----------------------------------------------------------------------------
-- elseif uri == "/Grades" then
--     ShowGrades()
--     render(A,"Grade A list")
--     render(B,"Grade B list")
--     render(C,"Grade C list")
-- ----------------------------------------------------------------------------
-- elseif uri == "/toppers" then
--     ShowTopper()
-- ----------------------------------------------------------------------------
-- elseif uri == "/ShowAverage" then
--     ShowAverage()
-- ----------------------------------------------------------------------------
-- elseif uri == "/report" or uri == "/report/" then
--     WriteFullReport()
--     ngx.header["Content-Type"] = "text/html"
--     ngx.say("<html><body style='font-family:Arial; text-align:center;'><h2 style=color:green;>&#10003; Full report generated successfully!</h2></body></html>")
-- ----------------------------------------------------------------------------
-- elseif uri == "/ResultSummary" then
--     ResultSummary()
-- ----------------------------------------------------------------------------
-- elseif uri == "/SearchByRank" then
--     ngx.req.read_body()
--     local args = ngx.req.get_post_args()
--     local input = tonumber(args.rank)

--     ngx.say([[
--         <html><head><title>Search by Rank</title></head>
--         <body style='font-family:Arial; text-align:center;'>
--         <h2>Search Student by &#128214 Rank</h2>
--         <form action="/SearchByRank" method="post">
--             Enter Rank: <input type="text" name="rank" />
--             <input type="submit" value="Search" />
--         </form>
--     ]])
--      SearchByRank(input)
-- ----------------------------------------------------------------------------
-- elseif uri == "/GenerateMarksheet" then
--     ngx.header["Content-Type"] = "text/html"

--     -- Always show the form first
--     ngx.say([[
--         <html>
--         <head><title>Generate Marksheet</title></head>
--         <body style="font-family:Arial; text-align:center;">
--             <h2>Generate &#128221 Marksheet by Student Name</h2>
--             <form method="post">
--                 Enter Student Name: <input type="text" name="studentname" />
--                 <input type="submit" value="Generate" />
--             </form>
--     ]])

--     -- Only process form if it's a POST request
--     if ngx.req.get_method() == "POST" then
--         ngx.req.read_body()
--         local args = ngx.req.get_post_args()
--         local name = args.studentname

--         if name and name:match("%S") then
--             GenerateMarksheet(name)
--         else
--             ngx.say("<p style='color:red;'>Invalid or empty name input.</p>")
--         end
--     end

--     ngx.say("</body></html>")
-- ----------------------------------------------------------------------------
-- else
--     ngx.say("Invalid route.")
-- end
---------------------------------------------------------------------------------
---------------------------------------------------------------------------------




---------------------------------------------------------------------------------
---------------------------------------------------------------------------------




---------------------------------------------------------------------------------------------------------
------------------------------------------------------------------------------------------------------



-- <!DOCTYPE html>
-- <html>
-- <head>
--     <img src="/images/Company_logo.png" alt="Company Logo" style="position: absolute; top: 15px; left: 15px; width: 150px;">
--     <!-- <img src="/images/Company_logo.png" alt="Company Logo" style="width:100%; max-height:150px;"> -->

--     <div id="datetime" 
--     style="position: absolute; top: 10px; right: 20px; font-size: 25px; font-weight: bold; color: #153D8A;">
--     </div>
--     <script>
--         setInterval(() => {
--             const now = new Date();
--             document.getElementById("datetime").innerText = now.toLocaleString();
--         }, 1000);
--     </script>

--     <title>Student Web App</title>
--     <style>
--         body {
--             background-color: #A5CCD7;
--             font-family: Arial, sans-serif;
--             text-align: center;
--             padding-top: 50px;
--         }
--         button {
--             padding: 15px 27px;
--             font-size: 16px;
--             margin: 15px;
--             background-color: #153D8A ;
--             font-weight:bold;
--             color: rgb(255, 255, 255);
--             border: rgba(0, 0, 0, 0);
--             border-radius: 25px;
--             cursor: pointer;
--             box-shadow: 2px 2px 20px #283a29;   /* Optional shadow */
--         }
--         button:hover {
--             background-color: #113fbe;
--         }
--     </style>

-- </head>


-- <body>

--     <!-- <h1>-:-:-:-  Student DataBase Web Application  -:-:-:- </h1> -->
--     <h1 style="
--     background-color: #00000062;       /* Bootstrap blue */
--     color: rgb(255, 255, 255);                    /* White text */
--     padding: 15px 30px;              /* Space around text */
--     text-align: center;              /* Centered text */
--     border-radius: 10px;             /* Rounded corners */
--     font-family: Arial, sans-serif;  /* Font style */
--     box-shadow: 2px 2px 50px #aaa;   /* Optional shadow */
--     ">
--     &#127891 Student DataBase &#128218 Web Application &#127891
--     </h1>

--     <hr style="border: none; height: 8px; background-color: black; width: 95%;">
--     <button onclick="window.location.href='/students'">Show All &#127891 Students</button>
--     <button onclick="window.location.href='/passed'">Show Passed &#9989 Students & Save</button>
--     <button onclick="window.location.href='/failed'">Show Failed &#10060 Students & Save</button>
--     <button onclick="window.location.href='/Grades'">Show Grade &#129351 &#129352 &#129353 wise List & Save</button>
--     <button onclick="window.location.href='/toppers'">Show 3 &#127942 Toppers &#128293</button>
--     <button onclick="window.location.href='/ShowAverage'">Show &#128161 Average</button>
--     <button onclick="window.location.href='/report'">Show full Report &#128218 & Save</button>
--     <button onclick="window.location.href='/ResultSummary'">Show Result &#128202 Summary & Save</button>
--     <button onclick="window.location.href='/SearchByRank'">Search &#128269 By Rank</button>
--     <button onclick="window.location.href='/GenerateMarksheet'">Generate &#128221 Marksheet by Name</button>
--     <button onclick="window.location.href='/GenerateAllMarksheet'">Generate &#128390 All Marksheet</button>
--     </form>
--     <hr style="border: none; height: 8px; background-color: black; width: 95%;">
--     <h3 style="
--     background-color: #00000062;       /* Bootstrap blue */
--     color: rgb(255, 255, 255);         /* White text */
--     padding: 15px 20px;              /* Space around text */
--     text-align: center;              /* Centered text */
--     border-radius: 10px;             /* Rounded corners */
--     font-family: Arial, sans-serif;  /* Font style */
--     box-shadow: 2px 2px 50px #aaa;   /* Optional shadow */
--     ">
--     &#9888 NOTE: Please keep your data file in this location &#128205 : <a href=" file:///E:/LUA/Output/students.csv " target="_blank">
--     "<u>E:\LUA\Output\students.csv</u>" </a> & Create 1 folder &#128194 named with <u>"Marksheets"</u> 
--     </h3>

--     <h3 style="text-align:center;"><span style="color:rgb(196, 192, 5);">&#9733;</span>
--     &#128268 Powered By : Niraj Siroya &#128372
--     <span style="color:rgb(196, 192, 5);">&#9733;</span> </h3>
--     <p>Amount: &#8377; 12,000</p>
--     <!-- <p>Copyright &copy; 2025 Student Web App</p> -->
--     <hr>
--     <p style="text-align:center; color: rgb(255, 0, 0); font-size: 16px;">
--     &copy 2025 Student Web App | Last Updated: 16-07-2025 10:45 AM </p>
--     <h4>Created Using : &#128187 LUA <a href = https://www.lua.org/docs.html>( Source Of LUA )</a>&#128187 </h4>
-- </body>
-- </html>


------------------------------------------------------------------------------------------------------
------------------------------------------------------------------------------------------------------

