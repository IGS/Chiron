# Running Kraken2 and Bracken - step by step
Author: Libby Reeves (ereeves7@jh.edu)

## Setting up Docker
If Docker is not yet installed on your machine, you will need to start with that. The installation varies by operating
system.

- [Mac Installation Instructions](https://docs.docker.com/desktop/setup/install/mac-install/)
- [Windows Installation Instructions](https://docs.docker.com/desktop/setup/install/windows-install/)
- [Linux Installation Instructions](https://docs.docker.com/desktop/setup/install/linux/)

If your installation was via the Docker Desktop app, you'll need to start the app in order to use Docker.

From the command line, you can check that Docker was correctly installed by running `docker --version`.

## Navigating the chiron-updates directories
The directories of interest for this tutorial are:
- `bin`: contains scripts to run many tools interactively or in predefined pipelines
- `docker`: contains Dockerfiles, build scripts, and other setup utility scripts for all Chiron Docker images
- `pipelines`: contains CWL (Common Workflow Language) pipelines for some Chiron tools
- `examples/hmp-subsampled`: contains a small example dataset for testing and tutorials

## Building the chiron-bracken Docker image
The chiron-bracken Docker image is not yet hosted on Docker Hub. Until it is, you will need to build it locally in order
to use it. Building is extremely simple. From `chiron-updates/docker/chiron-bracken`, build the image and verify that it
has built correctly with the following code:

```commandline
./build.sh
docker images
```
You should see these lines, or similar, show up:

```commandline
IMAGE                             ID             DISK USAGE   CONTENT SIZE   EXTRA
chiron-bracken:1.0.0              3fee6699f7c1        772MB          211MB        
chiron-bracken:latest             3fee6699f7c1        772MB          211MB  
```

## Installing Kraken2 and Bracken databases
These databases can most easily be sourced from https://benlangmead.github.io/aws-indexes/k2. In these indices, Kraken2 
databases and associated Bracken files are conveniently packaged together. The larger the database index you download, 
the more potentially accurate and specific your results might be, but as a good default baseline I have chosen 
`k2_standard_08_GB_20261022`, a version of the Standard database capped at 8 GB.

From `/docker/chiron-bracken`, run the script `./db_setup.sh`. You can optionally provide a path to a directory on your 
machine where you'd like to install the database. If no directory is specified, the script will attempt to install the 
database at `$HOME/.cache/dbs/kraken/k2_standard_08_GB_20261022`.

The script will first check if the database is already installed in the indicated directory. 

If it is installed, the output will look like this:
```commandline
Kraken database is already initialized in: <path_to_your_kraken_installation>
```
If not yet installed, the script will confirm with you that it is ok to download, then download to the target directory.

Output will look like this:
```commandline
Installing k2_standard_08_GB_20261022 database in: <path_to_your_kraken_installation>
This may take a while... Do you want to proceed? [y/N] y
--2026-12-15 03:16:00--  https://genome-idx.s3.amazonaws.com/kraken/k2_standard_08_GB_20261022.tar.gz
Resolving genome-idx.s3.amazonaws.com (genome-idx.s3.amazonaws.com)... 16.15.252.198, 16.15.253.223, 16.15.207.23, ...
Connecting to genome-idx.s3.amazonaws.com (genome-idx.s3.amazonaws.com)|16.15.252.198|:443... connected.
HTTP request sent, awaiting response... 200 OK
Length: 5936595768 (5.5G) [application/x-tar]
Saving to: 'temp.tar.gz'
... <progress bar while database downloads> ...
Kraken database installation completed.
```

## Running Kraken2 and Bracken pipeline
In the `bin` folder, you will find a script called `bracken_pipeline`. This script takes in a path to a list file
specifying the input reads to be analyzed, and a path to a configuration YAML file.

First, edit the `bracken_complete_config_template.yaml` file to specify the absolute path to your individual directory
where the Kraken2 and Bracken database was installed, and the number of threads you want to use for this process. The 
file should look like this when you're done:

```commandline
# number of threads to use in Kraken2 and Bracken execution
threads: 8
# path to the locally available Kraken2 / Bracken database
db_dir:
  class: Directory
  path: <path_to_your_database_directory>
```

Next, create a .list file or edit one of the pre-defined .list files in `examples/hmp-subsampled`. A list file is simply
a text file where each line indicates a different sample you want to analyze. Kraken2 and Bracken allow either one file
or two files (representing paired-end reads) per run.

As an example, `mixed.list` specifies that `_1.fq` and `_2.fq` paired-end read files should be run together, while the 
`_singleton.fq` file should be run individually. An edited version of `mixed.list` should look like this, with the
absolute path to your chiron-updates directory inserted where indicated.
```commandline
<path_to_chiron_updates>/examples/hmp-subsampled/subsampled_200k_1.fq,<path_to_chiron_updates>/examples/hmp-subsampled/subsampled_200k_2.fq
<path_to_chiron_updates>/examples/hmp-subsampled/subsampled_200k_singleton.fq
```

Finally, you're ready to run the pipeline. You can optionally specify an output directory where the output files of the
pipeline should be placed. From `bin`, run:
```commandline
./bracken_pipeline --input_file_list <path_to_list_file> --config_file <path_to_config_file> --out_dir <path_to_output_directory>
```
To run the default example, this could look like:
```commandline
./bracken_pipeline ../examples/hmp-subsampled/mixed.list --config_file ./bracken_complete_config_template.yaml --out_dir ../examples/hmp-subsampled
```
The tool may take a few minutes to run, and you will see command line output as the commands are run inside a 
chiron-bracken Docker container. When complete, the container will exit, and the output files in your specified output 
directory will look like this:
- `<prefix>.bracken.tsv`
- `<prefix>.breport`
- `<prefix>.k2report`
- `combined.k2report` (merged version of all .k2report files produced)
- `combined.breport` (merged version of all .breport files produced)

The prefix for each output file is determined by the prefix of the single file being run, or the longest common prefix 
of two paired-end files being run together. If two paired-end read files have no common prefix, the prefix defaults to 
"sample". If multiple lines in the input list file end up with the same prefix, the line index will be added to
distinguish between them.

## Running Kraken2 and Bracken interactively 
You do not have to use the predefined pipeline; you can have much more flexibility running a chiron-bracken container
interactively. To do so, from `bin`, run `./bracken_interactive`. You can optionally specify a path to the directory
where the Kraken2/Bracken database has been installed, and can optionally specify a local base directory, e.g. where 
your data are. Any files in this folder on your local machine will be available inside the container, and any files
saved to `/outputs` in the container will be available in the folder on your machine.

```commandline
./bracken_interactive --db $HOME/.cache/dbs/kraken/k2_standard_08_GB_20261022 --local-dir ../examples/hmp-subsampled
```

The command line output will look something like this, and from within the image you can then run Bracken, Kraken2, and 
any KrakenTools scripts such as `combine_kreports.py`, `filter_bracken_out.py`, etc.
```commandline
Saving files to /output in this Docker image will make them available in ../dev/bracken_tests/bracken_interactive outside of it.
LOCAL_BASE=<../dev/bracken_tests/bracken_interactive>
KRAKEN_DB_DIR=</Users/libbyreeves/.cache/dbs/kraken/k2_standard_08_GB_20261022>
+ docker run --rm -v ../dev/bracken_tests/bracken_interactive:/output -i -t --mount type=bind,src=/Users/libbyreeves/.cache/dbs/kraken/k2_standard_08_GB_20261022,dst=/db/kraken --entrypoint /bin/bash chiron-bracken:1.0.0 -lc 'export PATH="/opt/KrakenTools:$PATH"; exec bash'
WARNING: The requested image's platform (linux/amd64) does not match the detected host platform (linux/arm64/v8) and no specific platform was requested
root@ea5ed30ad1a6:/work# 
```


## Reference files
To learn more about Docker: [Docker Curriculum](https://docker-curriculum.com/)

To learn more about CWL pipelines: [CWL Quick Start](https://www.commonwl.org/user_guide/introduction/quick-start.html)

To learn more about Kraken2 and Bracken: [Metagenome analysis using the Kraken software suite](https://pmc.ncbi.nlm.nih.gov/articles/PMC9725748/)

For KrakenTools information: [KrakenTools GitHub](https://github.com/jenniferlu717/KrakenTools)

Kraken2 and Bracken databases: [Kraken2, KrakenUniq, and Bracken indexes](https://benlangmead.github.io/aws-indexes/k2#kraken2--bracken)