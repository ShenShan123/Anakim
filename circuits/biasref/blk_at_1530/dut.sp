* Adapted from Analog Circuits SKY130. analogtobi_1530, core. See docs/blocks.md.
.subckt blk_at_1530 vb1 vb2 vdd vout1 vss
Q1 n14 n14 vss external_npn
Q2 n13 n13 vss external_npn
${prefix}3 n14 n14 vss vss ${nmos} ${width}
${prefix}4 vout1 n14 vss vss ${nmos} ${width}
${prefix}5 n11 n13 n10 vss ${nmos} ${width}
${prefix}6 n8 n12 n10 vss ${nmos} ${width}
${prefix}7 n10 n6 vss vss ${nmos} ${width}
${prefix}8 n14 n8 vdd vdd ${pmos} ${mir}
${prefix}9 vout1 n11 vdd vdd ${pmos} ${mir}
${prefix}10 n11 n11 vdd vdd ${pmos} ${mir}
${prefix}11 n8 n8 vdd vdd ${pmos} ${mir}
${prefix}12 n6 n6 vss vss ${nmos} ${width}
${prefix}13 vb1 n7 vss vss ${nmos} ${width}
${prefix}14 n6 vb1 vdd vdd ${pmos} ${mir}
${prefix}15 vb1 vb1 vdd vdd ${pmos} ${mir}
${prefix}16 vb2 vb2 vdd vdd ${pmos} ${mir}
${prefix}17 n7 vb2 vdd vdd ${pmos} ${mir}
R18 n9 vss 10k
${prefix}19 n7 n7 vss vss ${nmos} ${width}
${prefix}20 vb2 n7 n9 vss ${nmos} ${width}
R21 vout1 n13 10k
R22 vout1 n12 10k
R23 n12 n14 10k
.model external_npn npn is=1e-15 bf=100 eg=1.11 xti=3
.ends blk_at_1530
