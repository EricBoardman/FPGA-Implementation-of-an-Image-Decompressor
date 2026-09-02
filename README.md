# FPGA Hardware Image Decompressor

Hardware implementation of an image decompression pipeline on an Altera DE2 FPGA.

The system receives a compressed `.mic17` image over UART, stores it in external SRAM, decompresses the image entirely in hardware, and outputs the reconstructed 320×240 RGB image to a VGA display.

## System Overview

The decompression pipeline consists of:

1. Variable-length lossless decoding
2. Dequantization
3. 8×8 inverse discrete cosine transform (IDCT)
4. Chroma interpolation / upsampling
5. YUV → RGB colour-space conversion
6. SRAM framebuffer storage
7. VGA display output

Data flow:

PC
↓ UART
Compressed `.mic17` Image
↓
SRAM
↓
Lossless Decoder
↓
Dequantization
↓
8×8 IDCT
↓
Chroma Upsampling
↓
YUV → RGB
↓
SRAM Framebuffer
↓
VGA Display

## Hardware Architecture

The decoder was implemented as a collection of finite-state machines and datapath modules that share access to external SRAM.

Key design components include:

- UART-to-SRAM interface
- SRAM controller and address generation
- Variable-length bitstream decoder
- Bitstream serializer
- Dequantization hardware
- Fixed-point 8×8 IDCT
- Chroma interpolation
- YUV-to-RGB conversion
- VGA framebuffer interface
- Control FSMs
- Embedded dual-port memory for intermediate data

## Lossless Decoder

The compressed bitstream uses variable-length prefix coding.

The hardware decoder identifies:

- zero runs
- positive-one runs
- negative-one runs
- 4-bit signed coefficients
- 9-bit signed coefficients
- zero-to-end-of-block codes

Coefficients are reconstructed into 8×8 blocks before being passed to the dequantization and IDCT stages.

## Fixed-Point IDCT

The inverse DCT was implemented using fixed-point arithmetic rather than floating point to reduce FPGA hardware complexity and resource usage.

Each decompressed image is processed as independent 8×8 blocks.

## Memory Architecture

External SRAM is shared between:

- compressed input data
- intermediate Y/U/V image data
- reconstructed RGB framebuffer
- VGA output

Control logic arbitrates SRAM access between the decoder, UART interface, and VGA controller.

## Verification

The design was validated incrementally using hardware simulation and FPGA testing.

Testing included:

- module-level simulation
- comparison against reference software output
- SRAM memory-content verification
- integration testing between decompression stages
- final validation on the Altera DE2 FPGA
- visual verification through VGA output

## Tools & Technologies

- Verilog / SystemVerilog
- Intel/Altera FPGA
- Altera DE2 Development Board
- Quartus
- UART
- VGA
- SRAM
- Fixed-point arithmetic
- Finite-state machines
- Digital signal processing

## What I Learned

This project gave me experience with:

- designing multi-stage digital datapaths
- FPGA memory architecture
- finite-state-machine design
- hardware/software verification
- fixed-point DSP implementations
- sharing limited FPGA resources between operations
- debugging timing and state-dependent hardware behaviour
- integrating UART, SRAM and VGA peripherals
- translating an algorithmic specification into synthesizable hardware
