# Assignment 2: R and HPC
## Loaded Dice?
### A.
For this I needed to make my function to simulate and generate the expected distribution of 2 fair dice. 
Starting off I make my function `roll` and it takes in a number through the variable `num_rolls`. 
Inside the function the empty column `roll_results` is created to later store the values.
`dice_one` and `dice_two` share the same code they are a sample of the number 1-6 for each value on the dice, and they are size of 1 for 1 each.
Then roll results is added to by for whatever number of `i` it is on its value is dice 1 + dice 2.
It then returns the `roll_results` at the end of the loop.
Then the simulation is done through calling the function and giving it the value 10,000 to simulate 10,000 rolls.
The expected distribution `exp_dist` is calculated through taking getting how many times each value appears in the table then dividing by the length which is how many times the dice were rolled and this gives us the expected distribution for each number.
We can see the distribution by using the `View()` command and then I also plotted a bar plot to also make things easier.
``` R
#Loaded Dice
#A
roll <- function(num_rolls){
  roll_results <- c()
  
  for(i in 1:num_rolls){
    dice_one <- sample(1:6, size = 1)
    dice_two <- sample(1:6, size = 1)
    roll_results[i] <- dice_one + dice_two
  }
  return(roll_results)
}

simulation <- roll(10000)

exp_dist <- table(simulation)/length(simulation)
View(exp_dist)
barplot(exp_dist)
```

### B
Using our function and values from `A.` I calculated the probability of 7, less than 7, and more than 7 being rolled.
First is my variable `ps` which is probability of seven, this is found through the sum of the times 7 was rolled in the simulation divided by the number of rolls.
Second is `pls` probability of less than 7. Then last is `pms` probability of more than 7, all found similarly.
My values were
```
> ps
[1] 0.1616
> pls
[1] 0.4147
> pms
[1] 0.4237
> 
```

I used `pcheck` just to make sure things were correct because all of added together should add to 1 and it did.
Then I finally used `paste0()` which is the same as `paste()` it just does it without spaces.
I pasted each value into its percentage of how much it happened.
```R
#B
ps <- sum(simulation == 7)/10000
pls <- sum(simulation < 7)/10000
pms <- sum(simulation > 7)/10000

pcheck <- ps + pls + pms
print(pcheck)

paste0("It was 7 ", ps*100, "% of the time")
paste0("It less than 7 ", pls*100, "% of the time")
paste0("It more than 7 ", pms*100, "% of the time")
```

### C
Now we are using the function again but in a little bit of a different way. The friend in the scenario bet on 5 rolls in a row.
I matched this by using the function for 5 rolls at a time but that was simulated 10,000 times.
The `bet_less` variable is sum of the rolls would add to less than 7 3 times, so this is simulated through rolls 1-3 being less than 7.
Then there is the `bet_sev` because they then bet it would be exactly 7 twice and this is done through rolls 4 and 5 being equal to 7.
Then with the and statement it puts in whether the bet that happened is `true` or `false`.
Then the `win_odds` are the sum of the trues in the simulation divided by the number of rolls to get the proportion of times this bet happened.
Then the percentage is simply calculated by taking the odds multiplied by 100.
Then this was pasted with the message.
```
> win_odds <- sum(simulation_two)/sim_two_rolls
> win_odds_percent <- win_odds * 100
> paste0("The odds of the bet happening are ", win_odds_percent, "%")
[1] "The odds of the bet happening are 0.11%"
```
```R
sim_two_rolls <- 10000
simulation_two <- c()

for(i in 1:sim_two_rolls){
  rolls <- roll(5)
  bet_less <- sum(rolls[1:3] < 7)
  bet_sev <- sum(rolls[4:5] == 7)
  simulation_two[i] <- bet_less == 3 & bet_sev == 2
}
win_odds <- sum(simulation_two)/sim_two_rolls
win_odds_percent <- win_odds * 100
paste0("The odds of the bet happening are ", win_odds_percent, "%")
```

## Calculating Final Grades
### A.
Up first was to create the function that calculates the final grades out of 100 for a student.
I imported `(readr)` so I could read the .csv then made the .csv named `student_grades`.
I named my function `calculate_grades` and it takes in a value I named `student`.
it gets the practice grades `prac_grade` by taking the mean of the columns for each graded section for each student.
It takes the mean `as.numeric` because I tried to just take mean at first then it gave me an error it should be a numeric value.
Then the `final_proj_grade` is calculated a little different because it has more specific guidelines.
Finally, the `grade_total` was calculated like instructed using our values from earlier then it returns the `grade_total`.
```R
#Calculating Final Grades
#A
library(readr)
student_grades <- read.csv("2214_Grades_sim.csv")

calculate_grades <- function(student){
  prac_grade <- mean(as.numeric(student_grades[student, 2:12]))
  asign_grade <- mean(as.numeric(student_grades[student, 13:14]))
  peer_grade <- mean(as.numeric(student_grades[student, 15:16]))
 
  final_proj_grade <- ((student_grades[student, 17]*0.05) 
  + (student_grades[student, 18]*0.10)
  + (student_grades[student, 19]*0.425)
  + (student_grades[student, 20]*0.425))
  
  grade_total <- (prac_grade*0.4) + (asign_grade*0.15)+ (peer_grade*0.15) + (final_proj_grade*0.3)
  return(grade_total)
}

Student_one_test <- calculate_grades(1)
print(Student_one_test)
```

### B.
For B I had to use the loop on the whole table, then create a column for the final grades. I also have code on here that applies to `C.` as well.
First is making the empty `Student_column` that will hold the values of the final grades.
Then the loop is wrapped in the variable `B_time` which uses the `system.time()` in order to see how long the code takes.
The loop goes through each row in our table and then uses the `calculate_grades()` function for `i` of the number it is working on to add the final grades to the column we made.
Then at the end a new column `Student_Final_Grades` is added to `student_grades` table and the values come from the loop.
I also print `B_time` here but that will be used in `C.`
```R
#B
Student_column <- c()

B_time <- system.time({
  for(i in 1:nrow(student_grades)){
    Student_column[i] <- calculate_grades(i)
  }
})

student_grades$Student_Final_Grades <- Student_column
print(B_time)
```

### C.
For this I have to use vectorization to do the same thing that was done in `B.`.
The code is very similar but `rowMeans()` is used here rather than just `mean()` and `as.numeric()` because it is stored as a vector so it used the whole column at once rather than looping through 1 by 1.
Then the grade total is added similarly to `A.`.
Then it prints `C_time` so we can compare the two now and see which is faster.
```R
#C
C_time <- system.time({
  v_prac_grade <- rowMeans(student_grades[, 2:12])
  v_asign_grade <- rowMeans(student_grades[, 13:14])
  v_peer_grade <- rowMeans(student_grades[, 15:16])
  
  v_final_proj_grade <- ((student_grades[, 17]*0.05) 
  + (student_grades[, 18]*0.10)
  + (student_grades[, 19]*0.425)
  + (student_grades[, 20]*0.425))
  
  v_grade_total <- (v_prac_grade*0.4) + (v_asign_grade*0.15) + (v_peer_grade*0.15) + (v_final_proj_grade*0.3)
})
print(C_time)
```

C and B time comparison, from this it seems like vectorization was faster and I'm sure the longer the loop is the larger B time would be.
```
> print(B_time)
   user  system elapsed 
   0.02    0.00    0.00
> print(C_time)
   user  system elapsed 
      0       0       0 
```

### D.
For this I had to create a function that calculates a letter grade from the final grade, then assign it to each student.
The function `letter_grade_calculator` is not that complicated it is just a large if statement with lots of if elses and then returns the `grade` at the end.
Then an empty column is made for the letter grades `Student_Letter_Grade`.
The loop goes through the rows in the `student_grades` table and then runs the function getting the values from the `Student_Final_Grades` column.
The column is then added to the table as the column `Letter_Grade` and then the output will be printed at the bottom of the code.
```R
#D
letter_grade_calculator <- function(grade_total){
  if(grade_total >=93){
    grade <- "A"
  } else if (grade_total >= 90){
    grade <- "A-"
  } else if (grade_total >= 87){
    grade <- "B+"
  } else if (grade_total >= 83){
    grade <- "B"
  } else if (grade_total >= 80){
    grade <- "B-"
  } else if (grade_total >= 77){
    grade <- "C+"
  } else if (grade_total >= 73){
    grade <- "C"
  } else if (grade_total >= 70){
    grade <- "C-"
  } else if (grade_total >= 67){
    grade <- "D+"
  } else if (grade_total >= 63){
    grade <- "D"
  } else if (grade_total >= 60){
    grade <- "D-"
  } else {
    grade <- "F"
  }
  return(grade)
}

Student_Letter_Grade <- c()
for(i in 1:nrow(student_grades)){
  Student_Letter_Grade[i] <- letter_grade_calculator(student_grades$Student_Final_Grades[i])
}
student_grades$Letter_Grade <- Student_Letter_Grade
View(student_grades)
print(student_grades$Letter_Grade)
```

Letter grades output
```
> print(student_grades$Letter_Grade)
 [1] "C+" "D-" "C-" "B"  "C"  "D+" "A"  "D+" "C+" "B+" "B"  "B"  "C" 
[14] "B"  "C+" "B"
```

## Parallelize That!
### A. & B.
I logged in then navigated to the designated space then made my folder. I the copied the directory `software` and the other two files to my folder.

```Bash
cd /scratch/marquezlab/BIOL2214
mkdir Chase_Zellman
cp ../download_clean_qc.sh download_clean_qc.sh
cp ../SampleList.txt SampleList.txt
cp -r ../software
```

### C.
I changed `sample=$sample` to `sample=$1` so it uses the first argument that it is given
```Bash
nano download_clean_qc.sh
```
Then to run the code for a job for each accession numbers I ran so for i in the 58 accessions, run a job named after the accession, using 8Gb of memory and 2CPUS like instructed, output the .log named after the accession and run the script for that accession of i.
The files are visible in the cluster.
```Bash
for i in `head -n 58 SampleList.txt`; do sbatch --account=biol2
214 --job-name=$i --mem=8G --cpus-per-task=2 --output=$i.log download_clean_qc.sh $i; done
```

















