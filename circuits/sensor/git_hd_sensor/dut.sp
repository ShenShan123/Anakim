* Resistively biased CMOS differential chain with a full bridge and limited readout
* Adapted from pinned Git sources. See docs/git-circuits.md.
.subckt git_hd_sensor strain out vdd vss
Rp1 vdd ip R='10k*(1-v(strain))'
Rp2 ip vss R='10k*(1+v(strain))'
Rm1 vdd im R='10k*(1+v(strain))'
Rm2 im vss R='10k*(1-v(strain))'
Eread buf vss vol='min(v(vdd),max(0,0.5*v(vdd)+av*v(op,om)))'
Rout buf out 1k
Rip0 ip gp0 'rtk*1k'
Rfp0 gp0 sp0 'rlk*1k'
Cop0 sp0 vss 50f
${prefix}h9_0 vss gp0 sp0 vss ${nmos} ${width}
${prefix}h9_1 vdd gp0 sp0 vdd ${pmos} ${width}
Rip1 sp0 gp1 'rtk*1k'
Rfp1 gp1 sp1 'rlk*1k'
Cop1 sp1 vss 50f
${prefix}h14_0 vss gp1 sp1 vss ${nmos} ${width}
${prefix}h14_1 vdd gp1 sp1 vdd ${pmos} ${width}
Rip2 sp1 gp2 'rtk*1k'
Rfp2 gp2 sp2 'rlk*1k'
Cop2 sp2 vss 50f
${prefix}h19_0 vss gp2 sp2 vss ${nmos} ${width}
${prefix}h19_1 vdd gp2 sp2 vdd ${pmos} ${width}
Rip3 sp2 gp3 'rtk*1k'
Rfp3 gp3 sp3 'rlk*1k'
Cop3 sp3 vss 50f
${prefix}h24_0 vss gp3 sp3 vss ${nmos} ${width}
${prefix}h24_1 vdd gp3 sp3 vdd ${pmos} ${width}
Rip4 sp3 gp4 'rtk*1k'
Rfp4 gp4 sp4 'rlk*1k'
Cop4 sp4 vss 50f
${prefix}h29_0 vss gp4 sp4 vss ${nmos} ${width}
${prefix}h29_1 vdd gp4 sp4 vdd ${pmos} ${width}
Rip5 sp4 gp5 'rtk*1k'
Rfp5 gp5 op 'rlk*1k'
Cop5 op vss 50f
${prefix}h34_0 vss gp5 op vss ${nmos} ${width}
${prefix}h34_1 vdd gp5 op vdd ${pmos} ${width}
Rim0 im gm0 'rtk*1k'
Rfm0 gm0 sm0 'rlk*1k'
Com0 sm0 vss 50f
${prefix}h39_0 vss gm0 sm0 vss ${nmos} ${width}
${prefix}h39_1 vdd gm0 sm0 vdd ${pmos} ${width}
Rim1 sm0 gm1 'rtk*1k'
Rfm1 gm1 sm1 'rlk*1k'
Com1 sm1 vss 50f
${prefix}h44_0 vss gm1 sm1 vss ${nmos} ${width}
${prefix}h44_1 vdd gm1 sm1 vdd ${pmos} ${width}
Rim2 sm1 gm2 'rtk*1k'
Rfm2 gm2 sm2 'rlk*1k'
Com2 sm2 vss 50f
${prefix}h49_0 vss gm2 sm2 vss ${nmos} ${width}
${prefix}h49_1 vdd gm2 sm2 vdd ${pmos} ${width}
Rim3 sm2 gm3 'rtk*1k'
Rfm3 gm3 sm3 'rlk*1k'
Com3 sm3 vss 50f
${prefix}h54_0 vss gm3 sm3 vss ${nmos} ${width}
${prefix}h54_1 vdd gm3 sm3 vdd ${pmos} ${width}
Rim4 sm3 gm4 'rtk*1k'
Rfm4 gm4 sm4 'rlk*1k'
Com4 sm4 vss 50f
${prefix}h59_0 vss gm4 sm4 vss ${nmos} ${width}
${prefix}h59_1 vdd gm4 sm4 vdd ${pmos} ${width}
Rim5 sm4 gm5 'rtk*1k'
Rfm5 gm5 om 'rlk*1k'
Com5 om vss 50f
${prefix}h64_0 vss gm5 om vss ${nmos} ${width}
${prefix}h64_1 vdd gm5 om vdd ${pmos} ${width}
.ends git_hd_sensor
