#!/bin/csh

setenv PATH "/usr/local_linux8/opt/gcc-9.2.0-rv32im/bin:/usr/local_linux8/opt/gcc-9.2.0-mips32/bin:${PATH}"

cd ..
source ./setup.csh
cd asm

make clean
foreach file (*.S)
    echo "Compiling $file ..."
    make riscv BENCHMARK=$file
end
cd ../scripts