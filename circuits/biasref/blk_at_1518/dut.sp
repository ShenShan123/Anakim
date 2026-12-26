* Adapted from Analog Circuits SKY130. analogtobi_1518, core. See docs/blocks.md.
.subckt blk_at_1518 vdd vout1 vss
Q1 n12 n12 vss external_npn
Q2 n11 n11 vss external_npn
${prefix}3 n12 n12 vss vss ${nmos} ${width}
${prefix}4 vout1 n12 vss vss ${nmos} ${width}
${prefix}5 n8 n11 n7 vss ${nmos} ${width}
${prefix}6 n6 n9 n7 vss ${nmos} ${width}
${prefix}7 n7 n4 vss vss ${nmos} ${width}
${prefix}8 n12 n6 vdd vdd ${pmos} ${mir}
${prefix}9 vout1 n8 vdd vdd ${pmos} ${mir}
${prefix}10 n8 n8 vdd vdd ${pmos} ${mir}
${prefix}11 n6 n6 vdd vdd ${pmos} ${mir}
${prefix}12 n4 n4 vss vss ${nmos} ${width}
${prefix}13 n4 n5 vdd vdd ${pmos} ${mir}
R14 vdd n10 10k
R15 n5 vss 10k
${prefix}16 n5 n5 n10 vdd ${pmos} ${mir}
R17 vout1 n11 10k
R18 vout1 n9 10k
R19 n9 n12 10k
.model external_npn npn is=1e-15 bf=100 eg=1.11 xti=3
.ends blk_at_1518
