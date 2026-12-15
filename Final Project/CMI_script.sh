#!/usr/bin/bash
#Startup
module load Miniconda3
source activate bioinformatics
module load SAMtools/1.18-GCC-12.3.0

#Add all the blast results into one file
cat all_blast_reverse_results/*.txt > All_Reverse_Results.txt
cp All_Reverse_Results.txt Final_Results/

echo "----------------------------------"
echo "All results file created"
echo "----------------------------------"

cat all_blast_opsin_fastas/*.fasta > All_Opsin_Results.fasta
cp All_Opsin_Results.fasta Final_Results/

echo "----------------------------------"
echo "All opsins file created"
echo "----------------------------------"

#Mafft --auto to align fasta in best way
mafft --auto All_Opsin_Results.fasta > Opsin_Results_Aligned.fasta
cp Opsin_Results_Aligned.fasta Final_Results/

echo "----------------------------------"
echo "Mafft done"
echo "----------------------------------"

#Iqtree the file to make tree file
iqtree -s Opsin_Results_Aligned.fasta -redo
cp Opsin_Results_Aligned.fasta.treefile Final_Results/

echo "----------------------------------"
echo "Iqtree done and Script done"
echo "----------------------------------"