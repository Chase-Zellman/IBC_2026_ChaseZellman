#!/usr/bin/bash
#Startup
module load Miniconda3
source activate bioinformatics
module load SAMtools/1.18-GCC-12.3.0

#Input Variable
accession="$1"
Xenopus_Tropicalis="GCF_000004195.4"

#Created dir for blast
mkdir ${accession}_anura_script_blast

#Create dir for all important files
mkdir ${accession}_output_files

#Download input proteome and unzip
datasets download genome accession ${accession} \
    --include protein \
    --filename ${accession}.zip
unzip -o ${accession}.zip

#Check to make sure proteome downloaded
echo "----------------------------------"
echo "Data downloaded for ${accession}.zip"
echo "----------------------------------"

#Blastdb for input and outputs into blast dir
makeblastdb -in "ncbi_dataset/data/${accession}"/*.faa \
    -out "${accession}_anura_script_blast/${accession}_db" \
    -dbtype prot \
    -title "${accession} Protein"

#Check to make sure blastdb was created
echo "----------------------------------"
echo "Blast database created for ${accession}"
echo "----------------------------------"

#Index created for proteome 
samtools faidx ncbi_dataset/data/${accession}/*.faa
cp ncbi_dataset/data/${accession}/protein.faa.fai ${accession}_output_files/

#Check to make sure index was created
echo "----------------------------------"
echo "Index created for ${accession}"
echo "----------------------------------"

#Blast Query is anura_all_opsins fasta against input db
blastp -query anura_all_opsins.fasta \
    -db "${accession}_anura_script_blast/${accession}_db" \
    -evalue 1e-6 \
    -outfmt 6 \
    -out ${accession}_anura_script_blast/${accession}_blast.txt

cp ${accession}_anura_script_blast/${accession}_blast.txt ${accession}_output_files/
cp ${accession}_anura_script_blast/${accession}_blast.txt all_blast_results/

#Check to make sure blastp ran
echo "----------------------------------"
echo "Blast results created for ${accession}"
echo "----------------------------------"

#Creates a txt file with the unique seq ID's from the blast results
cut -f 2 "${accession}_anura_script_blast/${accession}_blast.txt" | \
sort -u > ${accession}_anura_script_blast/${accession}_blastp_seqIDs.txt
cp ${accession}_anura_script_blast/${accession}_blastp_seqIDs.txt ${accession}_output_files/

#Check to make sure Seq ID's were extracted
echo "----------------------------------"
echo "Sequence IDs extracted for ${accession}"
echo "----------------------------------"

#Samtools creates an index of fasta information from the previous txt
samtools faidx ncbi_dataset/data/${accession}/*.faa \
    -r "${accession}_anura_script_blast/${accession}_blastp_seqIDs.txt" \
    -o "${accession}_anura_script_blast/${accession}_blastp_seqIDs.fasta"

cp ${accession}_anura_script_blast/${accession}_blastp_seqIDs.fasta ${accession}_output_files/

#Check to make sure index was created and that the blast was complete
echo "----------------------------------"
echo "Index created for ${accession} sequence IDs"
echo "Blast done for ${accession}"
echo "----------------------------------"

#Make dir for reverse blast
mkdir ${accession}_anura_script_reverse_blast

#Reverse blast query is fasta info of hits from first blast
blastp -query "${accession}_anura_script_blast/${accession}_blastp_seqIDs.fasta" \
    -db xt_db/"$Xenopus_Tropicalis"_db \
    -evalue 1e-6 \
    -outfmt "6 qseqid sseqid pident length mismatch gapopen qstart qend sstart send evalue bitscore stitle" \
    -out "${accession}_anura_script_reverse_blast/${accession}_blastp_seqID_"reverse_blast.txt

cp ${accession}_anura_script_reverse_blast/${accession}_blastp_seqID_reverse_blast.txt ${accession}_output_files/
cp ${accession}_anura_script_reverse_blast/${accession}_blastp_seqID_reverse_blast.txt all_blast_reverse_results/

#Check to make sure reverse blast ran
echo "----------------------------------"
echo "Blast results created for ${accession}_blastp_seqIDs.fasta"
echo "Reverse blast done for ${accession}"
echo "----------------------------------"

#Find the best hits from the reverse
awk '!seen[$1]++' ${accession}_anura_script_reverse_blast/${accession}_blastp_seqID_reverse_blast.txt \
> ${accession}_anura_script_reverse_blast/${accession}_blastp_seqID_reverse_blast_best.txt
cp ${accession}_anura_script_reverse_blast/${accession}_blastp_seqID_reverse_blast_best.txt ${accession}_output_files/

echo "----------------------------------"
echo "Best hits found for ${accession}"
echo "----------------------------------"

#Sorting to find what best hit sequences hit target opsins
grep 'XP_002937272.2\|NP_001090803.1\|NP_001096331.1\|NP_001119548.1' \
"${accession}_anura_script_reverse_blast/${accession}_blastp_seqID_reverse_blast_best.txt" \
> "${accession}_anura_script_reverse_blast/${accession}_blastp_opsin_matches.txt"
cp ${accession}_anura_script_reverse_blast/${accession}_blastp_opsin_matches.txt ${accession}_output_files/

echo "----------------------------------"
echo "Opsin matches done for ${accession}"
echo "----------------------------------"

# Creates a table with just the query, subjust, bitscore, and stitle
cut -f 1,2,12,13 "${accession}_anura_script_reverse_blast/${accession}_blastp_opsin_matches.txt" \
> "${accession}_anura_script_reverse_blast/${accession}_blastp_opsin_matches_sorted.txt"
cp "${accession}_anura_script_reverse_blast/${accession}_blastp_opsin_matches_sorted.txt" ${accession}_output_files/

echo "----------------------------------"
echo "Sorted file made for ${accession}"
echo "----------------------------------"

# Creates a txt file with the unique seq ID's from the sorted blast results
cut -f 1 "${accession}_anura_script_reverse_blast/${accession}_blastp_opsin_matches_sorted.txt" \
| sort -u > "${accession}_anura_script_reverse_blast/${accession}_blastp_opsin_seqIDs.txt"

# Creates a fasta file with the unique seq ID's from the reverse results
samtools faidx ncbi_dataset/data/${accession}/*.faa \
    -r "${accession}_anura_script_reverse_blast/${accession}_blastp_opsin_seqIDs.txt" \
    -o "${accession}_anura_script_reverse_blast/${accession}_blastp_opsin_seqIDs_index.fasta"
    cp "${accession}_anura_script_reverse_blast/${accession}_blastp_opsin_seqIDs_index.fasta" all_blast_opsin_fastas/
