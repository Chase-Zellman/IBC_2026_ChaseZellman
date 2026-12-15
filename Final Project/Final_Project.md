# Bash pipeline for exploring the loss of the SWS2 Opsin gene in poison frogs
Chase Zellman

## General Description
  The goal of this project was to be able to create a bash script that I could use for my research in finding the reason for the potential loss of the opsin gene in poison frogs. For background frogs and toads have four opsins and are primarily nocturnal. Poison frogs have three (allegedly missing SWS2) and are diurnal. The main output goal was a `.treefile` that would be able to be plotted allowing me to observe relationships from the data. The tree file is used to create a phylogeny that shows relation and similarity in this case proteins from species.
  The code was written in `Bash` and also used a variety of bioinformatic tools. [BLAST](https://blast.ncbi.nlm.nih.gov/Blast.cgi), [Miniconda](https://www.anaconda.com/docs/getting-started/miniconda/install/windows-gui-install), [NCBI](https://www.ncbi.nlm.nih.gov/), [Samtools](https://www.htslib.org/), and [IQ-Tree](https://iqtree.github.io/) were all used in the project and allowed me to be able to achieve my results. All of which can be researched further using the links. I used three different scripts in the process in order to run my code. One main script  `Anura_Pipeline_wgf_Script.sh` (note this was supposed to contain the glass frog but was taken out for final run) was the main script that held `OP_loop.sh` and `CMI_script.sh` which were run as jobs and performed most the work. This was run through Virginia Tech's Tinker Cliffs HPC. The end result was achieved with a `.treefile` that I can either plot in `R` or `Fig tree`.

## Algorithm and Usage Instructions
### Necessary Tools
The necessary tools that need to be installed in order to run this code are `Miniconda3`, `SAMtools/1.18-GCC-12.3.0` which should be able to be taken straight from the cluster, `Blast`, `Mafft`, `IQ-Tree`. Documentation and installation can be found at the previous links or in the sources.

### Data 
Data is either downloaded straight from [NCBI](https://www.ncbi.nlm.nih.gov/) or [research data](https://datadryad.org/dataset/doi:10.5061/dryad.zw3r2289j) that comes from a scientific paper and can be found through the link. 

### 1. Anura_Pipeline_wgf_Script.sh
  This is the main script ran normally on the cluster. It contains the other two scripts as well that will be run as jobs later in the script. The startup is pretty straightforward and loads my tools and envrionment. `input="$1"` is one of the most important pieces of code through the code because this is what takes first argument as the file to be sorted through. I then use `mkdir` to make all the directories that will hold future files. I then declare a variable for Xenopus Tropicalis (XT) my reverse blast species `Xenopus_Tropicalis="GCF_000004195.4"` in order to make things easier with writing code later. I then download XT's protein information and create a blast database we will use later for the reverse blast. My main loop for the code is next 
```Bash
while read -r accession; do
    sbatch --account=marquezlab_main --mem=10G --time=23:00:00 \
    --job-name=Opsin_Project${accession} --wait OP_loop.sh ${accession} &
done < "${input}"
wait
```
This reads through the file that we give it that contains our species `accessions` and goes line by line and submits a job for each species using the `OP_loop.sh`. Some important things I learned here was the `--wait`, `&`, and `wait` at the end of the script this submits all my jobs but then waits to move on with the script until each job is done running and the loop is done running. Then after this the `CMI_script.sh` is ran as a job as well and then the script is over. 

### 2. OP_loop.sh
  This is the longest script and does most of the work so I will not show as much code for this. It starts by loading my tools and the environment that will be needed similar to the script before. Then my variables are declared for the code and creates directories for the `accession` it is on in the loop. After that it downloads the protein information from that species genome and makes a blast database and an index for it. This then starts the first `BLAST` that uses that species vs. all the opsins in our `.fasta` file.
```Bash
blastp -query anura_all_opsins.fasta \
    -db "${accession}_anura_script_blast/${accession}_db" \
    -evalue 1e-6 \
    -outfmt 6 \
    -out ${accession}_anura_script_blast/${accession}_blast.txt
```
Then using a `cut -f 2` and `sort -u` on the file I am able to get the unique sequence ID's that hit from that species. I use `Samtools` to get the protein information for those sequences then I start the `reverse BLAST` which instead of comparing against the opsins we are comparing against `Xenopus Tropicalis` because we know it has the four genes we are looking for. I then use a `awk` statement to get the top hits from the results and then use `grep 'XP_002937272.2\|NP_001090803.1\|NP_001096331.1\|NP_001119548.1'` in order to find the target sequences that had a top hit against these protein sequences that are our four confirmed opsins. Finally it creates a `.txt` file with the unique top hits and creates a fasta file with them using `Samtools`

### CMI_Script.sh
Cleverly named "CMI" for combination, Mafft, IQtree this file does those actions in that order. Taking all the results from before it uses `cat` to get all the `.txt` from the results and then all the `.fasta` information into their respective combined files. Then ran through `Mafft` then the aligned file through `IQ-Tree` to create my final `.treefile`

## Analyses Performed and Results 
  I am able to analyze the results with `Fig Tree` a phylogenetic modeling tool. I have yet to be able to draw strong results or observations from the tree, however I am still working on making the figures looking nice and seeing which species hit with each of the four opsins then building another tree that shows that. 

## Sources
Sources can be found in the folders `Sources.md`
