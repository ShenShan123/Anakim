* Adapted from Analog Circuits SKY130. analogtobi_1490, core. See docs/blocks.md.
.subckt blk_at_1490 vb1 vb2 vb3 vdd vout1 vss
Q1 n17 n17 vss external_npn
Q2 n16 n16 vss external_npn
${prefix}3 n13 n10 vss vss ${nmos} ${width}
${prefix}4 n11 n10 vss vss ${nmos} ${width}
${prefix}5 n10 n8 n13 vss ${nmos} ${width}
${prefix}6 vout1 n8 n11 vss ${nmos} ${width}
${prefix}7 n14 n16 n7 vss ${nmos} ${width}
${prefix}8 n12 n15 n7 vss ${nmos} ${width}
${prefix}9 n7 vb2 vss vss ${nmos} ${width}
${prefix}10 n10 vb3 n12 vdd ${pmos} ${mir}
${prefix}11 vout1 vb3 n14 vdd ${pmos} ${mir}
${prefix}12 n14 vb1 vdd vdd ${pmos} ${mir}
${prefix}13 n12 vb1 vdd vdd ${pmos} ${mir}
${prefix}14 n17 n8 vss vss ${nmos} ${width}
${prefix}15 n8 n8 n17 vss ${nmos} ${width}
${prefix}16 n8 n9 vdd vdd ${pmos} ${mir}
R17 n9 vss 10k
${prefix}18 n9 n9 vdd vdd ${pmos} ${mir}
R19 vout1 n16 10k
R20 vout1 n15 10k
R21 n15 n17 10k
.model external_npn npn is=1e-15 bf=100 eg=1.11 xti=3
.ends blk_at_1490
