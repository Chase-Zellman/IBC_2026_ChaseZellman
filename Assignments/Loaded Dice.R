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

#B
ps <- sum(simulation == 7)/10000
pls <- sum(simulation < 7)/10000
pms <- sum(simulation > 7)/10000

pcheck <- ps + pls + pms
print(pcheck)

paste0("It was 7 ", ps*100, "% of the time")
paste0("It less than 7 ", pls*100, "% of the time")
paste0("It more than 7 ", pms*100, "% of the time")

#C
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

