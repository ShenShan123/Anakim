* Resistively biased CMOS differential chain with distributed capacitive loads
* Adapted from pinned Git sources. See docs/git-circuits.md.
.subckt git_hd_differential ip im op om vdd vss
Rip0 ip gp0 'rtk*1k'
Rfp0 gp0 sp0 'rlk*1k'
Cop0 sp0 vss 50f
${prefix}h3_0 vss gp0 sp0 vss ${nmos} ${width}
${prefix}h3_1 vdd gp0 sp0 vdd ${pmos} ${width}
Rip1 sp0 gp1 'rtk*1k'
Rfp1 gp1 a 'rlk*1k'
Cop1 a vss 50f
${prefix}h8_0 vss gp1 a vss ${nmos} ${width}
${prefix}h8_1 vdd gp1 a vdd ${pmos} ${width}
Rip2 a gp2 'rtk*1k'
Rfp2 gp2 sp2 'rlk*1k'
Cop2 sp2 vss 50f
${prefix}h13_0 vss gp2 sp2 vss ${nmos} ${width}
${prefix}h13_1 vdd gp2 sp2 vdd ${pmos} ${width}
Rip3 sp2 gp3 'rtk*1k'
Rfp3 gp3 sp3 'rlk*1k'
Cop3 sp3 vss 50f
${prefix}h18_0 vss gp3 sp3 vss ${nmos} ${width}
${prefix}h18_1 vdd gp3 sp3 vdd ${pmos} ${width}
Rip4 sp3 gp4 'rtk*1k'
Rfp4 gp4 sp4 'rlk*1k'
Cop4 sp4 vss 50f
${prefix}h23_0 vss gp4 sp4 vss ${nmos} ${width}
${prefix}h23_1 vdd gp4 sp4 vdd ${pmos} ${width}
Rip5 sp4 gp5 'rtk*1k'
Rfp5 gp5 op 'rlk*1k'
Cop5 op vss 50f
${prefix}h28_0 vss gp5 op vss ${nmos} ${width}
${prefix}h28_1 vdd gp5 op vdd ${pmos} ${width}
Rim0 im gm0 'rtk*1k'
Rfm0 gm0 sm0 'rlk*1k'
Com0 sm0 vss 50f
${prefix}h33_0 vss gm0 sm0 vss ${nmos} ${width}
${prefix}h33_1 vdd gm0 sm0 vdd ${pmos} ${width}
Rim1 sm0 gm1 'rtk*1k'
Rfm1 gm1 b 'rlk*1k'
Com1 b vss 50f
${prefix}h38_0 vss gm1 b vss ${nmos} ${width}
${prefix}h38_1 vdd gm1 b vdd ${pmos} ${width}
Rim2 b gm2 'rtk*1k'
Rfm2 gm2 sm2 'rlk*1k'
Com2 sm2 vss 50f
${prefix}h43_0 vss gm2 sm2 vss ${nmos} ${width}
${prefix}h43_1 vdd gm2 sm2 vdd ${pmos} ${width}
Rim3 sm2 gm3 'rtk*1k'
Rfm3 gm3 sm3 'rlk*1k'
Com3 sm3 vss 50f
${prefix}h48_0 vss gm3 sm3 vss ${nmos} ${width}
${prefix}h48_1 vdd gm3 sm3 vdd ${pmos} ${width}
Rim4 sm3 gm4 'rtk*1k'
Rfm4 gm4 sm4 'rlk*1k'
Com4 sm4 vss 50f
${prefix}h53_0 vss gm4 sm4 vss ${nmos} ${width}
${prefix}h53_1 vdd gm4 sm4 vdd ${pmos} ${width}
Rim5 sm4 gm5 'rtk*1k'
Rfm5 gm5 om 'rlk*1k'
Com5 om vss 50f
${prefix}h58_0 vss gm5 om vss ${nmos} ${width}
${prefix}h58_1 vdd gm5 om vdd ${pmos} ${width}
.ends git_hd_differential
