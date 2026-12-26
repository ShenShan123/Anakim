* SkyWater gate bank with a resistor ladder and summed output
* Adapted from pinned Git sources. See docs/git-circuits.md.
.subckt git_hd_linearizer_31 vin out vdd vss
Rt1 ref1 vss 'rk*1k'
Ri1 vin x1 'rk*10k'
Rf1 x1 y1 'rk*15k'
Rb1 x1 ref1 'rk*30k'
${prefix}h4_0 vss x1 y1 vss ${nmos} ${width}
${prefix}h4_1 vdd x1 y1 vdd ${pmos} ${mir}
${prefix}h6_0 vss y1 z1 vss ${nmos} ${width}
${prefix}h6_1 vdd y1 z1 vdd ${pmos} ${mir}
Rs1 z1 out 'rk*10k'
Rt2 ref2 ref1 'rk*1k'
Ri2 vin x2 'rk*10k'
Rf2 x2 y2 'rk*15k'
Rb2 x2 ref2 'rk*30k'
${prefix}h13_0 vss x2 y2 vss ${nmos} ${width}
${prefix}h13_1 vdd x2 y2 vdd ${pmos} ${mir}
${prefix}h15_0 vss y2 z2 vss ${nmos} ${width}
${prefix}h15_1 vdd y2 z2 vdd ${pmos} ${mir}
Rs2 z2 out 'rk*10k'
Rt3 ref3 ref2 'rk*1k'
Ri3 vin x3 'rk*10k'
Rf3 x3 y3 'rk*15k'
Rb3 x3 ref3 'rk*30k'
${prefix}h22_0 vss x3 y3 vss ${nmos} ${width}
${prefix}h22_1 vdd x3 y3 vdd ${pmos} ${mir}
${prefix}h24_0 vss y3 z3 vss ${nmos} ${width}
${prefix}h24_1 vdd y3 z3 vdd ${pmos} ${mir}
Rs3 z3 out 'rk*10k'
Rt4 ref4 ref3 'rk*1k'
Ri4 vin x4 'rk*10k'
Rf4 x4 y4 'rk*15k'
Rb4 x4 ref4 'rk*30k'
${prefix}h31_0 vss x4 y4 vss ${nmos} ${width}
${prefix}h31_1 vdd x4 y4 vdd ${pmos} ${mir}
${prefix}h33_0 vss y4 z4 vss ${nmos} ${width}
${prefix}h33_1 vdd y4 z4 vdd ${pmos} ${mir}
Rs4 z4 out 'rk*10k'
Rt5 ref5 ref4 'rk*1k'
Ri5 vin x5 'rk*10k'
Rf5 x5 y5 'rk*15k'
Rb5 x5 ref5 'rk*30k'
${prefix}h40_0 vss x5 y5 vss ${nmos} ${width}
${prefix}h40_1 vdd x5 y5 vdd ${pmos} ${mir}
${prefix}h42_0 vss y5 z5 vss ${nmos} ${width}
${prefix}h42_1 vdd y5 z5 vdd ${pmos} ${mir}
Rs5 z5 out 'rk*10k'
Rt6 ref6 ref5 'rk*1k'
Ri6 vin x6 'rk*10k'
Rf6 x6 y6 'rk*15k'
Rb6 x6 ref6 'rk*30k'
${prefix}h49_0 vss x6 y6 vss ${nmos} ${width}
${prefix}h49_1 vdd x6 y6 vdd ${pmos} ${mir}
${prefix}h51_0 vss y6 z6 vss ${nmos} ${width}
${prefix}h51_1 vdd y6 z6 vdd ${pmos} ${mir}
Rs6 z6 out 'rk*10k'
Rt7 ref7 ref6 'rk*1k'
Ri7 vin x7 'rk*10k'
Rf7 x7 y7 'rk*15k'
Rb7 x7 ref7 'rk*30k'
${prefix}h58_0 vss x7 y7 vss ${nmos} ${width}
${prefix}h58_1 vdd x7 y7 vdd ${pmos} ${mir}
${prefix}h60_0 vss y7 z7 vss ${nmos} ${width}
${prefix}h60_1 vdd y7 z7 vdd ${pmos} ${mir}
Rs7 z7 out 'rk*10k'
Rt8 ref8 ref7 'rk*1k'
Ri8 vin x8 'rk*10k'
Rf8 x8 y8 'rk*15k'
Rb8 x8 ref8 'rk*30k'
${prefix}h67_0 vss x8 y8 vss ${nmos} ${width}
${prefix}h67_1 vdd x8 y8 vdd ${pmos} ${mir}
${prefix}h69_0 vss y8 z8 vss ${nmos} ${width}
${prefix}h69_1 vdd y8 z8 vdd ${pmos} ${mir}
Rs8 z8 out 'rk*10k'
Rt9 ref9 ref8 'rk*1k'
Ri9 vin x9 'rk*10k'
Rf9 x9 y9 'rk*15k'
Rb9 x9 ref9 'rk*30k'
${prefix}h76_0 vss x9 y9 vss ${nmos} ${width}
${prefix}h76_1 vdd x9 y9 vdd ${pmos} ${mir}
${prefix}h78_0 vss y9 z9 vss ${nmos} ${width}
${prefix}h78_1 vdd y9 z9 vdd ${pmos} ${mir}
Rs9 z9 out 'rk*10k'
Rt10 ref10 ref9 'rk*1k'
Ri10 vin x10 'rk*10k'
Rf10 x10 y10 'rk*15k'
Rb10 x10 ref10 'rk*30k'
${prefix}h85_0 vss x10 y10 vss ${nmos} ${width}
${prefix}h85_1 vdd x10 y10 vdd ${pmos} ${mir}
${prefix}h87_0 vss y10 z10 vss ${nmos} ${width}
${prefix}h87_1 vdd y10 z10 vdd ${pmos} ${mir}
Rs10 z10 out 'rk*10k'
Rt11 ref11 ref10 'rk*1k'
Ri11 vin x11 'rk*10k'
Rf11 x11 y11 'rk*15k'
Rb11 x11 ref11 'rk*30k'
${prefix}h94_0 vss x11 y11 vss ${nmos} ${width}
${prefix}h94_1 vdd x11 y11 vdd ${pmos} ${mir}
${prefix}h96_0 vss y11 z11 vss ${nmos} ${width}
${prefix}h96_1 vdd y11 z11 vdd ${pmos} ${mir}
Rs11 z11 out 'rk*10k'
Rt12 ref12 ref11 'rk*1k'
Ri12 vin x12 'rk*10k'
Rf12 x12 y12 'rk*15k'
Rb12 x12 ref12 'rk*30k'
${prefix}h103_0 vss x12 y12 vss ${nmos} ${width}
${prefix}h103_1 vdd x12 y12 vdd ${pmos} ${mir}
${prefix}h105_0 vss y12 z12 vss ${nmos} ${width}
${prefix}h105_1 vdd y12 z12 vdd ${pmos} ${mir}
Rs12 z12 out 'rk*10k'
Rt13 ref13 ref12 'rk*1k'
Ri13 vin x13 'rk*10k'
Rf13 x13 y13 'rk*15k'
Rb13 x13 ref13 'rk*30k'
${prefix}h112_0 vss x13 y13 vss ${nmos} ${width}
${prefix}h112_1 vdd x13 y13 vdd ${pmos} ${mir}
${prefix}h114_0 vss y13 z13 vss ${nmos} ${width}
${prefix}h114_1 vdd y13 z13 vdd ${pmos} ${mir}
Rs13 z13 out 'rk*10k'
Rt14 ref14 ref13 'rk*1k'
Ri14 vin x14 'rk*10k'
Rf14 x14 y14 'rk*15k'
Rb14 x14 ref14 'rk*30k'
${prefix}h121_0 vss x14 y14 vss ${nmos} ${width}
${prefix}h121_1 vdd x14 y14 vdd ${pmos} ${mir}
${prefix}h123_0 vss y14 z14 vss ${nmos} ${width}
${prefix}h123_1 vdd y14 z14 vdd ${pmos} ${mir}
Rs14 z14 out 'rk*10k'
Rt15 ref15 ref14 'rk*1k'
Ri15 vin x15 'rk*10k'
Rf15 x15 y15 'rk*15k'
Rb15 x15 ref15 'rk*30k'
${prefix}h130_0 vss x15 y15 vss ${nmos} ${width}
${prefix}h130_1 vdd x15 y15 vdd ${pmos} ${mir}
${prefix}h132_0 vss y15 z15 vss ${nmos} ${width}
${prefix}h132_1 vdd y15 z15 vdd ${pmos} ${mir}
Rs15 z15 out 'rk*10k'
Rt16 ref16 ref15 'rk*1k'
Ri16 vin x16 'rk*10k'
Rf16 x16 y16 'rk*15k'
Rb16 x16 ref16 'rk*30k'
${prefix}h139_0 vss x16 y16 vss ${nmos} ${width}
${prefix}h139_1 vdd x16 y16 vdd ${pmos} ${mir}
${prefix}h141_0 vss y16 z16 vss ${nmos} ${width}
${prefix}h141_1 vdd y16 z16 vdd ${pmos} ${mir}
Rs16 z16 out 'rk*10k'
Rt17 ref17 ref16 'rk*1k'
Ri17 vin x17 'rk*10k'
Rf17 x17 y17 'rk*15k'
Rb17 x17 ref17 'rk*30k'
${prefix}h148_0 vss x17 y17 vss ${nmos} ${width}
${prefix}h148_1 vdd x17 y17 vdd ${pmos} ${mir}
${prefix}h150_0 vss y17 z17 vss ${nmos} ${width}
${prefix}h150_1 vdd y17 z17 vdd ${pmos} ${mir}
Rs17 z17 out 'rk*10k'
Rt18 ref18 ref17 'rk*1k'
Ri18 vin x18 'rk*10k'
Rf18 x18 y18 'rk*15k'
Rb18 x18 ref18 'rk*30k'
${prefix}h157_0 vss x18 y18 vss ${nmos} ${width}
${prefix}h157_1 vdd x18 y18 vdd ${pmos} ${mir}
${prefix}h159_0 vss y18 z18 vss ${nmos} ${width}
${prefix}h159_1 vdd y18 z18 vdd ${pmos} ${mir}
Rs18 z18 out 'rk*10k'
Rt19 ref19 ref18 'rk*1k'
Ri19 vin x19 'rk*10k'
Rf19 x19 y19 'rk*15k'
Rb19 x19 ref19 'rk*30k'
${prefix}h166_0 vss x19 y19 vss ${nmos} ${width}
${prefix}h166_1 vdd x19 y19 vdd ${pmos} ${mir}
${prefix}h168_0 vss y19 z19 vss ${nmos} ${width}
${prefix}h168_1 vdd y19 z19 vdd ${pmos} ${mir}
Rs19 z19 out 'rk*10k'
Rt20 ref20 ref19 'rk*1k'
Ri20 vin x20 'rk*10k'
Rf20 x20 y20 'rk*15k'
Rb20 x20 ref20 'rk*30k'
${prefix}h175_0 vss x20 y20 vss ${nmos} ${width}
${prefix}h175_1 vdd x20 y20 vdd ${pmos} ${mir}
${prefix}h177_0 vss y20 z20 vss ${nmos} ${width}
${prefix}h177_1 vdd y20 z20 vdd ${pmos} ${mir}
Rs20 z20 out 'rk*10k'
Rt21 ref21 ref20 'rk*1k'
Ri21 vin x21 'rk*10k'
Rf21 x21 y21 'rk*15k'
Rb21 x21 ref21 'rk*30k'
${prefix}h184_0 vss x21 y21 vss ${nmos} ${width}
${prefix}h184_1 vdd x21 y21 vdd ${pmos} ${mir}
${prefix}h186_0 vss y21 z21 vss ${nmos} ${width}
${prefix}h186_1 vdd y21 z21 vdd ${pmos} ${mir}
Rs21 z21 out 'rk*10k'
Rt22 ref22 ref21 'rk*1k'
Ri22 vin x22 'rk*10k'
Rf22 x22 y22 'rk*15k'
Rb22 x22 ref22 'rk*30k'
${prefix}h193_0 vss x22 y22 vss ${nmos} ${width}
${prefix}h193_1 vdd x22 y22 vdd ${pmos} ${mir}
${prefix}h195_0 vss y22 z22 vss ${nmos} ${width}
${prefix}h195_1 vdd y22 z22 vdd ${pmos} ${mir}
Rs22 z22 out 'rk*10k'
Rt23 ref23 ref22 'rk*1k'
Ri23 vin x23 'rk*10k'
Rf23 x23 y23 'rk*15k'
Rb23 x23 ref23 'rk*30k'
${prefix}h202_0 vss x23 y23 vss ${nmos} ${width}
${prefix}h202_1 vdd x23 y23 vdd ${pmos} ${mir}
${prefix}h204_0 vss y23 z23 vss ${nmos} ${width}
${prefix}h204_1 vdd y23 z23 vdd ${pmos} ${mir}
Rs23 z23 out 'rk*10k'
Rt24 ref24 ref23 'rk*1k'
Ri24 vin x24 'rk*10k'
Rf24 x24 y24 'rk*15k'
Rb24 x24 ref24 'rk*30k'
${prefix}h211_0 vss x24 y24 vss ${nmos} ${width}
${prefix}h211_1 vdd x24 y24 vdd ${pmos} ${mir}
${prefix}h213_0 vss y24 z24 vss ${nmos} ${width}
${prefix}h213_1 vdd y24 z24 vdd ${pmos} ${mir}
Rs24 z24 out 'rk*10k'
Rt25 ref25 ref24 'rk*1k'
Ri25 vin x25 'rk*10k'
Rf25 x25 y25 'rk*15k'
Rb25 x25 ref25 'rk*30k'
${prefix}h220_0 vss x25 y25 vss ${nmos} ${width}
${prefix}h220_1 vdd x25 y25 vdd ${pmos} ${mir}
${prefix}h222_0 vss y25 z25 vss ${nmos} ${width}
${prefix}h222_1 vdd y25 z25 vdd ${pmos} ${mir}
Rs25 z25 out 'rk*10k'
Rt26 ref26 ref25 'rk*1k'
Ri26 vin x26 'rk*10k'
Rf26 x26 y26 'rk*15k'
Rb26 x26 ref26 'rk*30k'
${prefix}h229_0 vss x26 y26 vss ${nmos} ${width}
${prefix}h229_1 vdd x26 y26 vdd ${pmos} ${mir}
${prefix}h231_0 vss y26 z26 vss ${nmos} ${width}
${prefix}h231_1 vdd y26 z26 vdd ${pmos} ${mir}
Rs26 z26 out 'rk*10k'
Rt27 ref27 ref26 'rk*1k'
Ri27 vin x27 'rk*10k'
Rf27 x27 y27 'rk*15k'
Rb27 x27 ref27 'rk*30k'
${prefix}h238_0 vss x27 y27 vss ${nmos} ${width}
${prefix}h238_1 vdd x27 y27 vdd ${pmos} ${mir}
${prefix}h240_0 vss y27 z27 vss ${nmos} ${width}
${prefix}h240_1 vdd y27 z27 vdd ${pmos} ${mir}
Rs27 z27 out 'rk*10k'
Rt28 ref28 ref27 'rk*1k'
Ri28 vin x28 'rk*10k'
Rf28 x28 y28 'rk*15k'
Rb28 x28 ref28 'rk*30k'
${prefix}h247_0 vss x28 y28 vss ${nmos} ${width}
${prefix}h247_1 vdd x28 y28 vdd ${pmos} ${mir}
${prefix}h249_0 vss y28 z28 vss ${nmos} ${width}
${prefix}h249_1 vdd y28 z28 vdd ${pmos} ${mir}
Rs28 z28 out 'rk*10k'
Rt29 ref29 ref28 'rk*1k'
Ri29 vin x29 'rk*10k'
Rf29 x29 y29 'rk*15k'
Rb29 x29 ref29 'rk*30k'
${prefix}h256_0 vss x29 y29 vss ${nmos} ${width}
${prefix}h256_1 vdd x29 y29 vdd ${pmos} ${mir}
${prefix}h258_0 vss y29 z29 vss ${nmos} ${width}
${prefix}h258_1 vdd y29 z29 vdd ${pmos} ${mir}
Rs29 z29 out 'rk*10k'
Rt30 ref30 ref29 'rk*1k'
Ri30 vin x30 'rk*10k'
Rf30 x30 y30 'rk*15k'
Rb30 x30 ref30 'rk*30k'
${prefix}h265_0 vss x30 y30 vss ${nmos} ${width}
${prefix}h265_1 vdd x30 y30 vdd ${pmos} ${mir}
${prefix}h267_0 vss y30 z30 vss ${nmos} ${width}
${prefix}h267_1 vdd y30 z30 vdd ${pmos} ${mir}
Rs30 z30 out 'rk*10k'
Rt31 ref31 ref30 'rk*1k'
Ri31 vin x31 'rk*10k'
Rf31 x31 y31 'rk*15k'
Rb31 x31 ref31 'rk*30k'
${prefix}h274_0 vss x31 y31 vss ${nmos} ${width}
${prefix}h274_1 vdd x31 y31 vdd ${pmos} ${mir}
${prefix}h276_0 vss y31 z31 vss ${nmos} ${width}
${prefix}h276_1 vdd y31 z31 vdd ${pmos} ${mir}
Rs31 z31 out 'rk*10k'
Rtop ref31 vdd 'rk*1k'
.ends git_hd_linearizer_31
