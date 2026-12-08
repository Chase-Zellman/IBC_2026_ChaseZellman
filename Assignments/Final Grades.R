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

#B
Student_column <- c()

B_time <- system.time({
  for(i in 1:nrow(student_grades)){
    Student_column[i] <- calculate_grades(i)
  }
})

student_grades$Student_Final_Grades <- Student_column
print(B_time)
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

