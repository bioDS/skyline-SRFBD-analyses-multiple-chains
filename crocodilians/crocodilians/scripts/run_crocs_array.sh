#!/bin/bash
#SBATCH --time=2000:00:00
#SBATCH --mem=10000M
#SBATCH --cpus-per-task=2
#SBATCH --output=../logs/slurm-%A_%a.out
#SBATCH --error=../logs/slurm-%A_%a.err
#SBATCH --job-name=crocs_array
#SBATCH --array=0-47
cd /mnt/crocodilian-conditioned-analysis/crocodilians/crocodilians

JAR_PATH=$(realpath  /mnt/crocodilian-conditioned-analysis/ssr.jar)
VERSION_DIR=$(realpath ~/skyline/SUMMER/skyline-SRFBD-validation/Intellij_module_versions)
XML_FILES=(xml_files/generated_xml/*.xml)
XML=${XML_FILES[$SLURM_ARRAY_TASK_ID]}
echo "Running task ${SLURM_ARRAY_TASK_ID}"
echo "XML file: $XML"

mkdir -p error_files

server_num=`printf "5%02d" "$SLURM_ARRAY_TASK_ID" `
printf "X server num: %s" $server_num

xvfb-run -e "error_files/$SLURM_JOB_ID-$SLURM_ARRAY_TASK_ID.log" -n $server_num  ~/skyline/zulu17.54.21-ca-fx-jdk17.0.13-linux_x64/bin/java -Djava.awt.headless=true -Dbeast.debug=true -Djava.library.path=/lib/x86_64-linux-gnu/  \
    --add-modules javafx.fxml,javafx.base \
    -jar "$JAR_PATH" -threads -1 -seed 42 \
    -D run={$SLURM_JOB_ID} \
    -version_file "$VERSION_DIR/version-ssr.xml" \
    -version_file "$VERSION_DIR/version-sr.xml" \
    -version_file "$VERSION_DIR/version-feast.xml" \
    -version_file "$VERSION_DIR/version-beast.xml" \
    -version_file "$VERSION_DIR/version-sa.xml" \
    -version_file "$VERSION_DIR/version-beastLabs.xml" \
    -version_file "$VERSION_DIR/version-mm.xml" \
    -version_file "$VERSION_DIR/version-beastfx.xml" \
    -loglevel trace \
    -beagle_SSE  \
    -overwrite "$XML"

process_id=$!
printf "Return code: %s" $RC

kill $process_id

rm -r /tmp/.X5$server_num-lock /tmp/.X11-unix/X5$server_num

#cd ../../

