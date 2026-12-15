#!/usr/bin/bash
#Startup
module load Miniconda3
source activate bioinformatics
module load SAMtools/1.18-GCC-12.3.0
cd opsin_project

#Input Variable
input="$1"

mkdir all_blast_results
mkdir all_blast_reverse_results
mkdir Final_Results
mkdir xt_db
mkdir all_blast_opsin_fastas

#Index for anura_all_opsins.fasta
samtools faidx anura_all_opsins.fasta
cp anura_all_opsins.fasta Final_Results/

#Creates variable for Xenpus Tropicalis, downloads proteome and unizps then makes blastdb
Xenopus_Tropicalis="GCF_000004195.4"

datasets download genome accession "$Xenopus_Tropicalis" \
    --include protein \
    --filename "$Xenopus_Tropicalis".zip
    unzip -o "$Xenopus_Tropicalis".zip

makeblastdb -in "ncbi_dataset/data/$Xenopus_Tropicalis"/*.faa \
    -out xt_db/"$Xenopus_Tropicalis"_db \
    -dbtype prot \
    -title "$Xenopus_Tropicalis Protein"

while read -r accession; do
    sbatch --account=marquezlab_main --mem=10G --time=23:00:00 \
    --job-name=Opsin_Project${accession} --wait OP_loop.sh ${accession} &
done < "${input}"
wait

sbatch --account=marquezlab_main --mem=10G --time=23:00:00 \
    --job-name=Opsin_Project_Combination --wait CMI_script.sh

echo "----------------------------------"
echo "All scripts done"
echo "----------------------------------"

