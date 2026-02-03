#!/bin/bash
# MTaP Linux Command Line Example Script
# This script demonstrates how to use MTaP package on Linux systems

echo "=========================================="
echo "MTaP Linux Command Line Example"
echo "=========================================="

# Create example data directory
EXAMPLE_DIR="example_data"
RESULTS_DIR="example_results"

mkdir -p "$EXAMPLE_DIR"
mkdir -p "$RESULTS_DIR"

echo ""
echo "1. Creating example OTU table..."
cat > "$EXAMPLE_DIR/otu_table.csv" << 'EOF'
OTU,Sample1,Sample2,Sample3,Sample4
OTU_001,100,50,75,120
OTU_002,200,150,180,220
OTU_003,50,25,30,40
OTU_004,300,280,320,350
OTU_005,80,70,65,90
EOF

echo "2. Creating example taxonomy table..."
cat > "$EXAMPLE_DIR/taxonomy_table.csv" << 'EOF'
OTU,Kingdom,Phylum,Class,Order,Family,Genus,Species
OTU_001,Bacteria,Firmicutes,Bacilli,Lactobacillales,Lactobacillaceae,Lactobacillus,Lactobacillus_casei
OTU_002,Bacteria,Proteobacteria,Gammaproteobacteria,Enterobacterales,Enterobacteriaceae,Escherichia,Escherichia_coli
OTU_003,Bacteria,Firmicutes,Clostridia,Clostridiales,Lachnospiraceae,Blautia,Blautia_producta
OTU_004,Bacteria,Bacteroidetes,Bacteroidia,Bacteroidales,Bacteroidaceae,Bacteroides,Bacteroides_fragilis
OTU_005,Bacteria,Actinobacteria,Actinobacteria,Bifidobacteriales,Bifidobacteriaceae,Bifidobacterium,Bifidobacterium_longum
EOF

echo "3. Running basic MTaP analysis..."
echo "   Command: Rscript -e \"MTaP::mtap_cli()\" $EXAMPLE_DIR/otu_table.csv $EXAMPLE_DIR/taxonomy_table.csv $RESULTS_DIR/basic_analysis"
Rscript -e "MTaP::mtap_cli()" "$EXAMPLE_DIR/otu_table.csv" "$EXAMPLE_DIR/taxonomy_table.csv" "$RESULTS_DIR/basic_analysis"

echo ""
echo "4. Running analysis with specified taxonomy hierarchy..."
echo "   Command: Rscript -e \"MTaP::mtap_cli()\" $EXAMPLE_DIR/otu_table.csv $EXAMPLE_DIR/taxonomy_table.csv $RESULTS_DIR/custom_hierarchy \"Phylum,Class,Order,Family\""
Rscript -e "MTaP::mtap_cli()" "$EXAMPLE_DIR/otu_table.csv" "$EXAMPLE_DIR/taxonomy_table.csv" "$RESULTS_DIR/custom_hierarchy" "Phylum,Class,Order,Family"

echo ""
echo "5. Checking generated files..."
echo "   Files in $RESULTS_DIR:"
ls -la "$RESULTS_DIR/" || echo "No results directory found"

echo ""
echo "6. Creating a batch processing example..."
cat > "batch_process.sh" << 'EOF'
#!/bin/bash
# Batch processing example for MTaP

SAMPLES=("sample1" "sample2" "sample3")

for SAMPLE in "${SAMPLES[@]}"; do
    echo "Processing: $SAMPLE"
    
    # Create dummy data (in real scenario, these would be your actual files)
    echo "OTU,Sample_${SAMPLE}" > "${SAMPLE}_otu.csv"
    echo "OTU_001,100" >> "${SAMPLE}_otu.csv"
    echo "OTU_002,200" >> "${SAMPLE}_otu.csv"
    
    echo "OTU,Phylum,Class" > "${SAMPLE}_tax.csv"
    echo "OTU_001,Firmicutes,Bacilli" >> "${SAMPLE}_tax.csv"
    echo "OTU_002,Proteobacteria,Gammaproteobacteria" >> "${SAMPLE}_tax.csv"
    
    # Run MTaP analysis
    Rscript -e "MTaP::mtap_cli()" "${SAMPLE}_otu.csv" "${SAMPLE}_tax.csv" "batch_results/${SAMPLE}"
    
    echo "Completed: $SAMPLE"
    echo "---"
done

echo "Batch processing complete!"
EOF

chmod +x batch_process.sh

echo ""
echo "7. Summary of Linux commands for MTaP:"
echo ""
echo "   # Install MTaP:"
echo "   Rscript -e \"install.packages('devtools')\""
echo "   Rscript -e \"devtools::install_github('CSU-ZAQ/MTaP')\""
echo ""
echo "   # Basic usage:"
echo "   Rscript -e \"MTaP::mtap_cli()\" otu.csv tax.csv output"
echo ""
echo "   # With taxonomy hierarchy:"
echo "   Rscript -e \"MTaP::mtap_cli()\" otu.csv tax.csv output \"Phylum,Class,Order\""
echo ""
echo "   # Get help:"
echo "   Rscript -e \"MTaP::mtap_help()\""
echo "   Rscript -e \"MTaP::mtap_cli_help()\""
echo ""
echo "=========================================="
echo "Example completed!"
echo "Check the $RESULTS_DIR directory for output files"
echo "=========================================="