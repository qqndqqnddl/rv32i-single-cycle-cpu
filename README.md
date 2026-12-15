# RV32I Single-Cycle CPU

SystemVerilog 로 설계한 RISC-V RV32I 단일 사이클 CPU 입니다.
RV32I 기본 정수 명령어 37 개 (ecall · ebreak · fence 제외) 를 1 clk 에 1 개씩 실행하고,
타입별 테스트와 C 프로그램 (함수 호출 · Stack) 으로 동작을 검증했습니다.

**프로젝트 페이지 :** https://qqndqqnddl.github.io/rv32i-single-cycle-cpu/

![Block diagram](docs/img/block.jpg)

## 구조

| 모듈 | 역할 |
|---|---|
| `rv32i_top` | CPU 와 명령어 · 데이터 메모리 연결 (하버드 구조) |
| `rv32i_cpu` | Control Unit 과 Datapath 연결 |
| `rv32i_control_unit` | opcode · funct3 · funct7 → rf_we, alusrc, alu_control, wbsrc, itype, dwe, branch, jal, jalr |
| `rv32i_datapath` | PC, Register File, Imm Extend, ALU, Write-back MUX |
| `instruction_mem` | 명령어 ROM (32bit × 256) |
| `data_memory` | 데이터 RAM (8bit × 256, byte 주소, little endian) |

## 폴더

```
rtl/          RTL 소스 (pkg/rv32i_pkg.sv 포함)
tb/           testbench
sim/c_adder/  C 프로그램 (main.c) 과 어셈블 listing
docs/         프로젝트 페이지 (GitHub Pages)
```

## 검증

- **타입별 테스트** : 리셋 시 x_i = i 로 초기화 후 R · I · S · IL · U · B · J · JL 순서로 실행.
                      분기 · 점프가 맞으면 `addi x6, x6, 100` 을 건너뛰어 x6 = 6 으로 남음 → 31 개 레지스터와 Data Memory 가 기대값과 일치.
- **C 프로그램** : `while (a < 10) { a++; sum = adder(a, sum); }` → sum = 55 (M[232] = 0x37), lui = 0x12345678.
  main → adder 호출 시 stack frame (sp 256 → 224 → 192) 과 ra · s0 저장 / 복구를 Verdi 파형으로 확인.

## 시뮬레이션

Synopsys VCS + Verdi 사용. `+define+SIM_DEBUG` 로 레지스터를 x_i = i 로 초기화합니다.
`rtl/rv32i_instr.rom` 은 C 프로그램 (sim/c_adder/main.c) 을 어셈블한 41 word ROM 이고, `rv32i_pkg.sv` 의 `SIM_ROM` 으로 불러옵니다. testbench 는 2700 ns 동안 실행합니다.
