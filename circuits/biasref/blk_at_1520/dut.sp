* Adapted from Analog Circuits SKY130. analogtobi_1520, core. See docs/blocks.md.
.subckt blk_at_1520 vb1 vdd vout1 vss
Q1 n13 n13 vss external_npn
Q2 n12 n12 vss external_npn
${prefix}3 n13 n13 vss vss ${nmos} ${width}
${prefix}4 vout1 n13 vss vss ${nmos} ${width}
${prefix}5 n10 n12 n9 vss ${nmos} ${width}
${prefix}6 n7 n11 n9 vss ${nmos} ${width}
${prefix}7 n9 n5 vss vss ${nmos} ${width}
${prefix}8 n13 n7 vdd vdd ${pmos} ${mir}
${prefix}9 vout1 n10 vdd vdd ${pmos} ${mir}
${prefix}10 n10 n10 vdd vdd ${pmos} ${mir}
${prefix}11 n7 n7 vdd vdd ${pmos} ${mir}
${prefix}12 n5 n5 vss vss ${nmos} ${width}
${prefix}13 n5 n6 vdd vdd ${pmos} ${mir}
${prefix}14 n6 n6 vdd vdd ${pmos} ${mir}
${prefix}15 vb1 n6 vdd vdd ${pmos} ${mir}
R16 n8 vss 10k
${prefix}17 vb1 vb1 vss vss ${nmos} ${width}
${prefix}18 n6 vb1 n8 vss ${nmos} ${width}
R19 vout1 n12 10k
R20 vout1 n11 10k
R21 n11 n13 10k
.model external_npn npn is=1e-15 bf=100 eg=1.11 xti=3
.ends blk_at_1520
