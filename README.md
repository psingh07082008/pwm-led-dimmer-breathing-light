# PWM LED Dimmer and Breathing Light

Variable duty-cycle PWM built from a counter and a comparator, with a breathing (fade in / fade out) effect and adjustable speed.
Written in Verilog for the **Real Digital Boolean Board** (Xilinx Spartan-7 XC7S50-CSGA324) and built with **AMD Vivado**.

Digital System Design project (course UEC612P), Thapar Institute of Engineering and Technology, Department of Electronics & Communication Engineering.

![Block diagram](docs/block_diagram.png)

## Features

- **Variable duty cycle:** set the LED brightness from 0 % to 100 % with the slide switches (1 % resolution).
- **Breathing light:** the duty cycle automatically ramps up and down like a triangle wave.
- **Adjustable speed:** four breathing speeds, from about 0.4 s to 4 s per breath.
- **1 kHz PWM** from a 100 MHz clock, so there is no visible flicker.
- **Safe inputs:** every switch passes through a 2-flip-flop synchronizer.
- **Clean design:** one clock domain, a clock-enable `tick` instead of derived clocks, and small reusable modules.

## Board controls

| Control | Function |
|---|---|
| `sw[6:0]` | Manual brightness in binary, 0 to 100 (values above 100 are treated as 100) |
| `sw[7]` | Mode: `0` = manual dimmer, `1` = breathing light |
| `sw[9:8]` | Breathing speed: `00` = about 0.4 s, `01` = about 1 s, `10` = about 2 s, `11` = about 4 s per breath |
| `btn[0]` | Reset (active high) |
| `led[0]` (LD0) | PWM output |

Example: `sw[7]=0` and `sw[6:0]=0110010` gives 50 % brightness.

## Repository layout

```
rtl/            Synthesizable Verilog modules
  pwm_user_control_top.v   Top module (set this as the synthesis top)
  sync_2ff.v               2-flop synchronizer for the switches
  clock_divider_4speed.v   Tick generator with 4 selectable intervals
  breathing_controller.v   Triangle-wave brightness generator
  duty_select.v            Manual / breathing brightness multiplexer
  pwm_led_dimmer.v         PWM wrapper
  pwm_counter.v            PWM sawtooth counter
  pwm_comparator.v         Counter vs. duty threshold comparator
sim/
  tb_pwm_user_control.v    Testbench (set this as the simulation top)
constraints/
  pwm_user_control.xdc     Boolean board pin assignments and clock constraint
docs/
  block_diagram.png
```

## How it works

```
sw[9:0] -> sync_2ff -> clock_divider_4speed -> tick -> breathing_controller -> duty_select -> pwm_led_dimmer -> led[0]
                 \--------------------- sw_s[6:0] (manual), sw_s[7] (mode) --------^
```

1. `sync_2ff` aligns the switches to the clock.
2. `clock_divider_4speed` emits a one-cycle `tick` every 2, 5, 10 or 20 ms.
3. `breathing_controller` moves the brightness one step per `tick` (0 to 100 and back, about 200 steps per breath).
4. `duty_select` picks the manual value or the breathing value.
5. `pwm_led_dimmer` compares a 0 to 99,999 counter with `(PWM_PERIOD/100) * duty_level` to create the PWM waveform.

| Quantity | Value |
|---|---|
| Clock | 100 MHz (10 ns) |
| PWM period / frequency | 100,000 cycles = 1 ms / 1 kHz |
| Duty resolution | 1 % (1000 cycles = 10 us per step) |
| Time per brightness step | 2 / 5 / 10 / 20 ms |
| Time per breath (about 200 steps) | about 0.4 / 1 / 2 / 4 s |

## Build and run in Vivado

1. Create an RTL project for the part `xc7s50csga324-1`.
2. Add all files in `rtl/` as **Design Sources** and set `pwm_user_control_top` as the top module.
3. Add `sim/tb_pwm_user_control.v` as a **Simulation Source** and set `tb_pwm_user_control` as the simulation top.
4. Add `constraints/pwm_user_control.xdc` as a **Constraint** file.
5. Run Behavioral Simulation. In the waveform, view `duty_level` (unsigned decimal, analog) and `led[0]`.
6. Run Synthesis, Implementation and Generate Bitstream.
7. Open Hardware Manager, connect the board and program the device.

The testbench overrides the parameters with small values (`CLK_FREQ=100000`, `PWM_PERIOD=100`, intervals 1/2/3/4) so that it runs in about 4 ms of simulated time. The design is identical to the hardware version.

## Pin assignments

| Port | Pin | Board part |
|---|---|---|
| `clk` | F14 | 100 MHz oscillator |
| `sw[0]` to `sw[9]` | V2, U2, U1, T2, T1, R2, R1, P2, P1, N2 | SW0 to SW9 |
| `btn[0]` | J2 | BTN0 (reset) |
| `led[0]` | G1 | LD0 |

## Team (Group 2F3 (2F32))

- Devendra Kumar
- Sneha Kumari
- Mankirat Kaur
- Piyush Singh

## License

Released under the MIT License (see `LICENSE`).
