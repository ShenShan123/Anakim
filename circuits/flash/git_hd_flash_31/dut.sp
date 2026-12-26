* SkyWater gate bank with a resistor ladder and summed output
* Adapted from pinned Git sources. See docs/git-circuits.md.
.subckt git_hd_flash_31 vin out vdd vss
Rt1 ref1 vss 'rk*1k'
Ecmp1 x1 vss vol='0.5*v(vdd)*(1-tanh(20*v(vin,ref1)/vd))'
${prefix}h2_0 vss x1 raw1 vss ${nmos} ${width}
${prefix}h2_1 vdd x1 raw1 vdd ${pmos} ${mir}
${prefix}h4_0 vss h4_6 z1 vss ${nmos} ${width}
${prefix}h4_1 h4_6 raw1 vdd vdd ${pmos} ${mir}
${prefix}h4_2 h4_6 raw1 vss vss ${nmos} ${width}
${prefix}h4_3 vdd h4_6 z1 vdd ${pmos} ${mir}
Rs1 z1 out 'rk*10k'
Rt2 ref2 ref1 'rk*1k'
Ecmp2 x2 vss vol='0.5*v(vdd)*(1-tanh(20*v(vin,ref2)/vd))'
${prefix}h11_0 vss x2 raw2 vss ${nmos} ${width}
${prefix}h11_1 vdd x2 raw2 vdd ${pmos} ${mir}
${prefix}h13_0 vss h13_6 z2 vss ${nmos} ${width}
${prefix}h13_1 h13_6 raw2 vdd vdd ${pmos} ${mir}
${prefix}h13_2 h13_6 raw2 vss vss ${nmos} ${width}
${prefix}h13_3 vdd h13_6 z2 vdd ${pmos} ${mir}
Rs2 z2 out 'rk*10k'
Rt3 ref3 ref2 'rk*1k'
Ecmp3 x3 vss vol='0.5*v(vdd)*(1-tanh(20*v(vin,ref3)/vd))'
${prefix}h20_0 vss x3 raw3 vss ${nmos} ${width}
${prefix}h20_1 vdd x3 raw3 vdd ${pmos} ${mir}
${prefix}h22_0 vss h22_6 z3 vss ${nmos} ${width}
${prefix}h22_1 h22_6 raw3 vdd vdd ${pmos} ${mir}
${prefix}h22_2 h22_6 raw3 vss vss ${nmos} ${width}
${prefix}h22_3 vdd h22_6 z3 vdd ${pmos} ${mir}
Rs3 z3 out 'rk*10k'
Rt4 ref4 ref3 'rk*1k'
Ecmp4 x4 vss vol='0.5*v(vdd)*(1-tanh(20*v(vin,ref4)/vd))'
${prefix}h29_0 vss x4 raw4 vss ${nmos} ${width}
${prefix}h29_1 vdd x4 raw4 vdd ${pmos} ${mir}
${prefix}h31_0 vss h31_6 z4 vss ${nmos} ${width}
${prefix}h31_1 h31_6 raw4 vdd vdd ${pmos} ${mir}
${prefix}h31_2 h31_6 raw4 vss vss ${nmos} ${width}
${prefix}h31_3 vdd h31_6 z4 vdd ${pmos} ${mir}
Rs4 z4 out 'rk*10k'
Rt5 ref5 ref4 'rk*1k'
Ecmp5 x5 vss vol='0.5*v(vdd)*(1-tanh(20*v(vin,ref5)/vd))'
${prefix}h38_0 vss x5 raw5 vss ${nmos} ${width}
${prefix}h38_1 vdd x5 raw5 vdd ${pmos} ${mir}
${prefix}h40_0 vss h40_6 z5 vss ${nmos} ${width}
${prefix}h40_1 h40_6 raw5 vdd vdd ${pmos} ${mir}
${prefix}h40_2 h40_6 raw5 vss vss ${nmos} ${width}
${prefix}h40_3 vdd h40_6 z5 vdd ${pmos} ${mir}
Rs5 z5 out 'rk*10k'
Rt6 ref6 ref5 'rk*1k'
Ecmp6 x6 vss vol='0.5*v(vdd)*(1-tanh(20*v(vin,ref6)/vd))'
${prefix}h47_0 vss x6 raw6 vss ${nmos} ${width}
${prefix}h47_1 vdd x6 raw6 vdd ${pmos} ${mir}
${prefix}h49_0 vss h49_6 z6 vss ${nmos} ${width}
${prefix}h49_1 h49_6 raw6 vdd vdd ${pmos} ${mir}
${prefix}h49_2 h49_6 raw6 vss vss ${nmos} ${width}
${prefix}h49_3 vdd h49_6 z6 vdd ${pmos} ${mir}
Rs6 z6 out 'rk*10k'
Rt7 ref7 ref6 'rk*1k'
Ecmp7 x7 vss vol='0.5*v(vdd)*(1-tanh(20*v(vin,ref7)/vd))'
${prefix}h56_0 vss x7 raw7 vss ${nmos} ${width}
${prefix}h56_1 vdd x7 raw7 vdd ${pmos} ${mir}
${prefix}h58_0 vss h58_6 z7 vss ${nmos} ${width}
${prefix}h58_1 h58_6 raw7 vdd vdd ${pmos} ${mir}
${prefix}h58_2 h58_6 raw7 vss vss ${nmos} ${width}
${prefix}h58_3 vdd h58_6 z7 vdd ${pmos} ${mir}
Rs7 z7 out 'rk*10k'
Rt8 ref8 ref7 'rk*1k'
Ecmp8 x8 vss vol='0.5*v(vdd)*(1-tanh(20*v(vin,ref8)/vd))'
${prefix}h65_0 vss x8 raw8 vss ${nmos} ${width}
${prefix}h65_1 vdd x8 raw8 vdd ${pmos} ${mir}
${prefix}h67_0 vss h67_6 z8 vss ${nmos} ${width}
${prefix}h67_1 h67_6 raw8 vdd vdd ${pmos} ${mir}
${prefix}h67_2 h67_6 raw8 vss vss ${nmos} ${width}
${prefix}h67_3 vdd h67_6 z8 vdd ${pmos} ${mir}
Rs8 z8 out 'rk*10k'
Rt9 ref9 ref8 'rk*1k'
Ecmp9 x9 vss vol='0.5*v(vdd)*(1-tanh(20*v(vin,ref9)/vd))'
${prefix}h74_0 vss x9 raw9 vss ${nmos} ${width}
${prefix}h74_1 vdd x9 raw9 vdd ${pmos} ${mir}
${prefix}h76_0 vss h76_6 z9 vss ${nmos} ${width}
${prefix}h76_1 h76_6 raw9 vdd vdd ${pmos} ${mir}
${prefix}h76_2 h76_6 raw9 vss vss ${nmos} ${width}
${prefix}h76_3 vdd h76_6 z9 vdd ${pmos} ${mir}
Rs9 z9 out 'rk*10k'
Rt10 ref10 ref9 'rk*1k'
Ecmp10 x10 vss vol='0.5*v(vdd)*(1-tanh(20*v(vin,ref10)/vd))'
${prefix}h83_0 vss x10 raw10 vss ${nmos} ${width}
${prefix}h83_1 vdd x10 raw10 vdd ${pmos} ${mir}
${prefix}h85_0 vss h85_6 z10 vss ${nmos} ${width}
${prefix}h85_1 h85_6 raw10 vdd vdd ${pmos} ${mir}
${prefix}h85_2 h85_6 raw10 vss vss ${nmos} ${width}
${prefix}h85_3 vdd h85_6 z10 vdd ${pmos} ${mir}
Rs10 z10 out 'rk*10k'
Rt11 ref11 ref10 'rk*1k'
Ecmp11 x11 vss vol='0.5*v(vdd)*(1-tanh(20*v(vin,ref11)/vd))'
${prefix}h92_0 vss x11 raw11 vss ${nmos} ${width}
${prefix}h92_1 vdd x11 raw11 vdd ${pmos} ${mir}
${prefix}h94_0 vss h94_6 z11 vss ${nmos} ${width}
${prefix}h94_1 h94_6 raw11 vdd vdd ${pmos} ${mir}
${prefix}h94_2 h94_6 raw11 vss vss ${nmos} ${width}
${prefix}h94_3 vdd h94_6 z11 vdd ${pmos} ${mir}
Rs11 z11 out 'rk*10k'
Rt12 ref12 ref11 'rk*1k'
Ecmp12 x12 vss vol='0.5*v(vdd)*(1-tanh(20*v(vin,ref12)/vd))'
${prefix}h101_0 vss x12 raw12 vss ${nmos} ${width}
${prefix}h101_1 vdd x12 raw12 vdd ${pmos} ${mir}
${prefix}h103_0 vss h103_6 z12 vss ${nmos} ${width}
${prefix}h103_1 h103_6 raw12 vdd vdd ${pmos} ${mir}
${prefix}h103_2 h103_6 raw12 vss vss ${nmos} ${width}
${prefix}h103_3 vdd h103_6 z12 vdd ${pmos} ${mir}
Rs12 z12 out 'rk*10k'
Rt13 ref13 ref12 'rk*1k'
Ecmp13 x13 vss vol='0.5*v(vdd)*(1-tanh(20*v(vin,ref13)/vd))'
${prefix}h110_0 vss x13 raw13 vss ${nmos} ${width}
${prefix}h110_1 vdd x13 raw13 vdd ${pmos} ${mir}
${prefix}h112_0 vss h112_6 z13 vss ${nmos} ${width}
${prefix}h112_1 h112_6 raw13 vdd vdd ${pmos} ${mir}
${prefix}h112_2 h112_6 raw13 vss vss ${nmos} ${width}
${prefix}h112_3 vdd h112_6 z13 vdd ${pmos} ${mir}
Rs13 z13 out 'rk*10k'
Rt14 ref14 ref13 'rk*1k'
Ecmp14 x14 vss vol='0.5*v(vdd)*(1-tanh(20*v(vin,ref14)/vd))'
${prefix}h119_0 vss x14 raw14 vss ${nmos} ${width}
${prefix}h119_1 vdd x14 raw14 vdd ${pmos} ${mir}
${prefix}h121_0 vss h121_6 z14 vss ${nmos} ${width}
${prefix}h121_1 h121_6 raw14 vdd vdd ${pmos} ${mir}
${prefix}h121_2 h121_6 raw14 vss vss ${nmos} ${width}
${prefix}h121_3 vdd h121_6 z14 vdd ${pmos} ${mir}
Rs14 z14 out 'rk*10k'
Rt15 ref15 ref14 'rk*1k'
Ecmp15 x15 vss vol='0.5*v(vdd)*(1-tanh(20*v(vin,ref15)/vd))'
${prefix}h128_0 vss x15 raw15 vss ${nmos} ${width}
${prefix}h128_1 vdd x15 raw15 vdd ${pmos} ${mir}
${prefix}h130_0 vss h130_6 z15 vss ${nmos} ${width}
${prefix}h130_1 h130_6 raw15 vdd vdd ${pmos} ${mir}
${prefix}h130_2 h130_6 raw15 vss vss ${nmos} ${width}
${prefix}h130_3 vdd h130_6 z15 vdd ${pmos} ${mir}
Rs15 z15 out 'rk*10k'
Rt16 ref16 ref15 'rk*1k'
Ecmp16 x16 vss vol='0.5*v(vdd)*(1-tanh(20*v(vin,ref16)/vd))'
${prefix}h137_0 vss x16 raw16 vss ${nmos} ${width}
${prefix}h137_1 vdd x16 raw16 vdd ${pmos} ${mir}
${prefix}h139_0 vss h139_6 z16 vss ${nmos} ${width}
${prefix}h139_1 h139_6 raw16 vdd vdd ${pmos} ${mir}
${prefix}h139_2 h139_6 raw16 vss vss ${nmos} ${width}
${prefix}h139_3 vdd h139_6 z16 vdd ${pmos} ${mir}
Rs16 z16 out 'rk*10k'
Rt17 ref17 ref16 'rk*1k'
Ecmp17 x17 vss vol='0.5*v(vdd)*(1-tanh(20*v(vin,ref17)/vd))'
${prefix}h146_0 vss x17 raw17 vss ${nmos} ${width}
${prefix}h146_1 vdd x17 raw17 vdd ${pmos} ${mir}
${prefix}h148_0 vss h148_6 z17 vss ${nmos} ${width}
${prefix}h148_1 h148_6 raw17 vdd vdd ${pmos} ${mir}
${prefix}h148_2 h148_6 raw17 vss vss ${nmos} ${width}
${prefix}h148_3 vdd h148_6 z17 vdd ${pmos} ${mir}
Rs17 z17 out 'rk*10k'
Rt18 ref18 ref17 'rk*1k'
Ecmp18 x18 vss vol='0.5*v(vdd)*(1-tanh(20*v(vin,ref18)/vd))'
${prefix}h155_0 vss x18 raw18 vss ${nmos} ${width}
${prefix}h155_1 vdd x18 raw18 vdd ${pmos} ${mir}
${prefix}h157_0 vss h157_6 z18 vss ${nmos} ${width}
${prefix}h157_1 h157_6 raw18 vdd vdd ${pmos} ${mir}
${prefix}h157_2 h157_6 raw18 vss vss ${nmos} ${width}
${prefix}h157_3 vdd h157_6 z18 vdd ${pmos} ${mir}
Rs18 z18 out 'rk*10k'
Rt19 ref19 ref18 'rk*1k'
Ecmp19 x19 vss vol='0.5*v(vdd)*(1-tanh(20*v(vin,ref19)/vd))'
${prefix}h164_0 vss x19 raw19 vss ${nmos} ${width}
${prefix}h164_1 vdd x19 raw19 vdd ${pmos} ${mir}
${prefix}h166_0 vss h166_6 z19 vss ${nmos} ${width}
${prefix}h166_1 h166_6 raw19 vdd vdd ${pmos} ${mir}
${prefix}h166_2 h166_6 raw19 vss vss ${nmos} ${width}
${prefix}h166_3 vdd h166_6 z19 vdd ${pmos} ${mir}
Rs19 z19 out 'rk*10k'
Rt20 ref20 ref19 'rk*1k'
Ecmp20 x20 vss vol='0.5*v(vdd)*(1-tanh(20*v(vin,ref20)/vd))'
${prefix}h173_0 vss x20 raw20 vss ${nmos} ${width}
${prefix}h173_1 vdd x20 raw20 vdd ${pmos} ${mir}
${prefix}h175_0 vss h175_6 z20 vss ${nmos} ${width}
${prefix}h175_1 h175_6 raw20 vdd vdd ${pmos} ${mir}
${prefix}h175_2 h175_6 raw20 vss vss ${nmos} ${width}
${prefix}h175_3 vdd h175_6 z20 vdd ${pmos} ${mir}
Rs20 z20 out 'rk*10k'
Rt21 ref21 ref20 'rk*1k'
Ecmp21 x21 vss vol='0.5*v(vdd)*(1-tanh(20*v(vin,ref21)/vd))'
${prefix}h182_0 vss x21 raw21 vss ${nmos} ${width}
${prefix}h182_1 vdd x21 raw21 vdd ${pmos} ${mir}
${prefix}h184_0 vss h184_6 z21 vss ${nmos} ${width}
${prefix}h184_1 h184_6 raw21 vdd vdd ${pmos} ${mir}
${prefix}h184_2 h184_6 raw21 vss vss ${nmos} ${width}
${prefix}h184_3 vdd h184_6 z21 vdd ${pmos} ${mir}
Rs21 z21 out 'rk*10k'
Rt22 ref22 ref21 'rk*1k'
Ecmp22 x22 vss vol='0.5*v(vdd)*(1-tanh(20*v(vin,ref22)/vd))'
${prefix}h191_0 vss x22 raw22 vss ${nmos} ${width}
${prefix}h191_1 vdd x22 raw22 vdd ${pmos} ${mir}
${prefix}h193_0 vss h193_6 z22 vss ${nmos} ${width}
${prefix}h193_1 h193_6 raw22 vdd vdd ${pmos} ${mir}
${prefix}h193_2 h193_6 raw22 vss vss ${nmos} ${width}
${prefix}h193_3 vdd h193_6 z22 vdd ${pmos} ${mir}
Rs22 z22 out 'rk*10k'
Rt23 ref23 ref22 'rk*1k'
Ecmp23 x23 vss vol='0.5*v(vdd)*(1-tanh(20*v(vin,ref23)/vd))'
${prefix}h200_0 vss x23 raw23 vss ${nmos} ${width}
${prefix}h200_1 vdd x23 raw23 vdd ${pmos} ${mir}
${prefix}h202_0 vss h202_6 z23 vss ${nmos} ${width}
${prefix}h202_1 h202_6 raw23 vdd vdd ${pmos} ${mir}
${prefix}h202_2 h202_6 raw23 vss vss ${nmos} ${width}
${prefix}h202_3 vdd h202_6 z23 vdd ${pmos} ${mir}
Rs23 z23 out 'rk*10k'
Rt24 ref24 ref23 'rk*1k'
Ecmp24 x24 vss vol='0.5*v(vdd)*(1-tanh(20*v(vin,ref24)/vd))'
${prefix}h209_0 vss x24 raw24 vss ${nmos} ${width}
${prefix}h209_1 vdd x24 raw24 vdd ${pmos} ${mir}
${prefix}h211_0 vss h211_6 z24 vss ${nmos} ${width}
${prefix}h211_1 h211_6 raw24 vdd vdd ${pmos} ${mir}
${prefix}h211_2 h211_6 raw24 vss vss ${nmos} ${width}
${prefix}h211_3 vdd h211_6 z24 vdd ${pmos} ${mir}
Rs24 z24 out 'rk*10k'
Rt25 ref25 ref24 'rk*1k'
Ecmp25 x25 vss vol='0.5*v(vdd)*(1-tanh(20*v(vin,ref25)/vd))'
${prefix}h218_0 vss x25 raw25 vss ${nmos} ${width}
${prefix}h218_1 vdd x25 raw25 vdd ${pmos} ${mir}
${prefix}h220_0 vss h220_6 z25 vss ${nmos} ${width}
${prefix}h220_1 h220_6 raw25 vdd vdd ${pmos} ${mir}
${prefix}h220_2 h220_6 raw25 vss vss ${nmos} ${width}
${prefix}h220_3 vdd h220_6 z25 vdd ${pmos} ${mir}
Rs25 z25 out 'rk*10k'
Rt26 ref26 ref25 'rk*1k'
Ecmp26 x26 vss vol='0.5*v(vdd)*(1-tanh(20*v(vin,ref26)/vd))'
${prefix}h227_0 vss x26 raw26 vss ${nmos} ${width}
${prefix}h227_1 vdd x26 raw26 vdd ${pmos} ${mir}
${prefix}h229_0 vss h229_6 z26 vss ${nmos} ${width}
${prefix}h229_1 h229_6 raw26 vdd vdd ${pmos} ${mir}
${prefix}h229_2 h229_6 raw26 vss vss ${nmos} ${width}
${prefix}h229_3 vdd h229_6 z26 vdd ${pmos} ${mir}
Rs26 z26 out 'rk*10k'
Rt27 ref27 ref26 'rk*1k'
Ecmp27 x27 vss vol='0.5*v(vdd)*(1-tanh(20*v(vin,ref27)/vd))'
${prefix}h236_0 vss x27 raw27 vss ${nmos} ${width}
${prefix}h236_1 vdd x27 raw27 vdd ${pmos} ${mir}
${prefix}h238_0 vss h238_6 z27 vss ${nmos} ${width}
${prefix}h238_1 h238_6 raw27 vdd vdd ${pmos} ${mir}
${prefix}h238_2 h238_6 raw27 vss vss ${nmos} ${width}
${prefix}h238_3 vdd h238_6 z27 vdd ${pmos} ${mir}
Rs27 z27 out 'rk*10k'
Rt28 ref28 ref27 'rk*1k'
Ecmp28 x28 vss vol='0.5*v(vdd)*(1-tanh(20*v(vin,ref28)/vd))'
${prefix}h245_0 vss x28 raw28 vss ${nmos} ${width}
${prefix}h245_1 vdd x28 raw28 vdd ${pmos} ${mir}
${prefix}h247_0 vss h247_6 z28 vss ${nmos} ${width}
${prefix}h247_1 h247_6 raw28 vdd vdd ${pmos} ${mir}
${prefix}h247_2 h247_6 raw28 vss vss ${nmos} ${width}
${prefix}h247_3 vdd h247_6 z28 vdd ${pmos} ${mir}
Rs28 z28 out 'rk*10k'
Rt29 ref29 ref28 'rk*1k'
Ecmp29 x29 vss vol='0.5*v(vdd)*(1-tanh(20*v(vin,ref29)/vd))'
${prefix}h254_0 vss x29 raw29 vss ${nmos} ${width}
${prefix}h254_1 vdd x29 raw29 vdd ${pmos} ${mir}
${prefix}h256_0 vss h256_6 z29 vss ${nmos} ${width}
${prefix}h256_1 h256_6 raw29 vdd vdd ${pmos} ${mir}
${prefix}h256_2 h256_6 raw29 vss vss ${nmos} ${width}
${prefix}h256_3 vdd h256_6 z29 vdd ${pmos} ${mir}
Rs29 z29 out 'rk*10k'
Rt30 ref30 ref29 'rk*1k'
Ecmp30 x30 vss vol='0.5*v(vdd)*(1-tanh(20*v(vin,ref30)/vd))'
${prefix}h263_0 vss x30 raw30 vss ${nmos} ${width}
${prefix}h263_1 vdd x30 raw30 vdd ${pmos} ${mir}
${prefix}h265_0 vss h265_6 z30 vss ${nmos} ${width}
${prefix}h265_1 h265_6 raw30 vdd vdd ${pmos} ${mir}
${prefix}h265_2 h265_6 raw30 vss vss ${nmos} ${width}
${prefix}h265_3 vdd h265_6 z30 vdd ${pmos} ${mir}
Rs30 z30 out 'rk*10k'
Rt31 ref31 ref30 'rk*1k'
Ecmp31 x31 vss vol='0.5*v(vdd)*(1-tanh(20*v(vin,ref31)/vd))'
${prefix}h272_0 vss x31 raw31 vss ${nmos} ${width}
${prefix}h272_1 vdd x31 raw31 vdd ${pmos} ${mir}
${prefix}h274_0 vss h274_6 z31 vss ${nmos} ${width}
${prefix}h274_1 h274_6 raw31 vdd vdd ${pmos} ${mir}
${prefix}h274_2 h274_6 raw31 vss vss ${nmos} ${width}
${prefix}h274_3 vdd h274_6 z31 vdd ${pmos} ${mir}
Rs31 z31 out 'rk*10k'
Rtop ref31 vdd 'rk*1k'
.ends git_hd_flash_31
