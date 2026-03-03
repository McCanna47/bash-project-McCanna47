# Bash Project

## Checklist

<!-- This is an example of how to check the boxes -->
```md
- [x] This task is complete.
```

- [x] Described script purpose.
- [x] Added example command(s) to run the script.
- [x] Included example input files needed to run the script.
- [x] Filled out the self-evaluation.
- [x] Filled out the self-reflection.

## Script Purpose

For my bash project I decided to do a Weak Password File Auditor which aims to analyze plaintext password lists and idetift weak passwords based on specified requirements.

### Example Usage
<!-- Provide example command(s) to run your script -->
```bash
./bash_project.sh -f 1-test-passwords
./bash_project.sh -f 1-test-passwords -m 9 -n -s -u -l -v
./bash_project.sh -f 1-test-passwords -n -s -o report.txt
./bash_project.sh -h
```

## Self-Evaluation

How many points out of 85 do you deserve on this assignment: `85`

### Justify the score you gave yourself
i belive this meets all the requirements listed in the rubric and it is fully functional. I taylored my project for cyber security, it uses getops options, there is a fully functional -h flag, the output changes based on the flags inputed, it uses regex expressions, it reads input files and it supports simple password list.
## Self-Reflection

### What did you learn that you found interesting?
I learned that regex doesnt have to be spure omplacted to function efficently. I was concerned that my script was too simple in how it ran through processes but as I added more it seemed to work better when each section was kept simple.
### What parts of the assignment did you find most challenging?
I found it hard to get the initial structure started. Once I got the flow of the project down it was just up to the time spent researching each portion that got a little tricky
### How long did it take you to finish this assignment?
This assignment took about 6.5 hours