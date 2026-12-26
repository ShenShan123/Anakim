* Resistively biased CMOS differential chain with a differential gm-C biquad
* Adapted from pinned Git sources. See docs/git-circuits.md.
.subckt git_hd_filter ip im op om vdd vss
Ecm cm vss vol='v(vdd)*0.5'
Rip0 ip gp0 20k
Rfp0 gp0 sp0 24k
Cop0 sp0 vss 50f
${prefix}h4_0 vss gp0 sp0 vss ${nmos} ${width}
${prefix}h4_1 vdd gp0 sp0 vdd ${pmos} ${width}
Rip1 sp0 gp1 20k
Rfp1 gp1 sp1 24k
Cop1 sp1 vss 50f
${prefix}h9_0 vss gp1 sp1 vss ${nmos} ${width}
${prefix}h9_1 vdd gp1 sp1 vdd ${pmos} ${width}
Rip2 sp1 gp2 20k
Rfp2 gp2 sp2 24k
Cop2 sp2 vss 50f
${prefix}h14_0 vss gp2 sp2 vss ${nmos} ${width}
${prefix}h14_1 vdd gp2 sp2 vdd ${pmos} ${width}
Rip3 sp2 gp3 20k
Rfp3 gp3 sp3 24k
Cop3 sp3 vss 50f
${prefix}h19_0 vss gp3 sp3 vss ${nmos} ${width}
${prefix}h19_1 vdd gp3 sp3 vdd ${pmos} ${width}
Rip4 sp3 gp4 20k
Rfp4 gp4 sp4 24k
Cop4 sp4 vss 50f
${prefix}h24_0 vss gp4 sp4 vss ${nmos} ${width}
${prefix}h24_1 vdd gp4 sp4 vdd ${pmos} ${width}
Rip5 sp4 gp5 20k
Rfp5 gp5 sp5 24k
Cop5 sp5 vss 50f
${prefix}h29_0 vss gp5 sp5 vss ${nmos} ${width}
${prefix}h29_1 vdd gp5 sp5 vdd ${pmos} ${width}
Gsp cm bp cur='gmu*1u*(v(sp5,cm)-damp*v(bp,cm)-v(op,cm))'
Gip cm op cur='gmu*1u*v(bp,cm)'
Cbp bp cm 'cpf*1p'
Clp op cm 'cpf*1p'
Rim0 im gm0 20k
Rfm0 gm0 sm0 24k
Com0 sm0 vss 50f
${prefix}h38_0 vss gm0 sm0 vss ${nmos} ${width}
${prefix}h38_1 vdd gm0 sm0 vdd ${pmos} ${width}
Rim1 sm0 gm1 20k
Rfm1 gm1 sm1 24k
Com1 sm1 vss 50f
${prefix}h43_0 vss gm1 sm1 vss ${nmos} ${width}
${prefix}h43_1 vdd gm1 sm1 vdd ${pmos} ${width}
Rim2 sm1 gm2 20k
Rfm2 gm2 sm2 24k
Com2 sm2 vss 50f
${prefix}h48_0 vss gm2 sm2 vss ${nmos} ${width}
${prefix}h48_1 vdd gm2 sm2 vdd ${pmos} ${width}
Rim3 sm2 gm3 20k
Rfm3 gm3 sm3 24k
Com3 sm3 vss 50f
${prefix}h53_0 vss gm3 sm3 vss ${nmos} ${width}
${prefix}h53_1 vdd gm3 sm3 vdd ${pmos} ${width}
Rim4 sm3 gm4 20k
Rfm4 gm4 sm4 24k
Com4 sm4 vss 50f
${prefix}h58_0 vss gm4 sm4 vss ${nmos} ${width}
${prefix}h58_1 vdd gm4 sm4 vdd ${pmos} ${width}
Rim5 sm4 gm5 20k
Rfm5 gm5 sm5 24k
Com5 sm5 vss 50f
${prefix}h63_0 vss gm5 sm5 vss ${nmos} ${width}
${prefix}h63_1 vdd gm5 sm5 vdd ${pmos} ${width}
Gsm cm bm cur='gmu*1u*(v(sm5,cm)-damp*v(bm,cm)-v(om,cm))'
Gim cm om cur='gmu*1u*v(bm,cm)'
Cbm bm cm 'cpf*1p'
Clm om cm 'cpf*1p'
.ends git_hd_filter
