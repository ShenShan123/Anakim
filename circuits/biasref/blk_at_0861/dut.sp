* Adapted from Analog Circuits SKY130. analogtobi_0861, core. See docs/blocks.md.
.subckt blk_at_0861 ib1 vb1 vb2 vb3 vdd vout1 vss
R1 vout1 n11 10k
R2 n13 n10 10k
R3 vout1 n13 10k
Q4 n11 n11 vss external_npn
Q5 n10 n10 vss external_npn
${prefix}6 n8 vb2 n12 vdd ${pmos} ${mir}
${prefix}7 n9 vb3 vdd vdd ${pmos} ${mir}
${prefix}8 n12 vb3 vdd vdd ${pmos} ${mir}
${prefix}9 vout1 vb2 n9 vdd ${pmos} ${mir}
${prefix}10 n14 n8 vss vss ${nmos} ${width}
${prefix}11 n8 vb1 n14 vss ${nmos} ${width}
${prefix}12 n15 n8 vss vss ${nmos} ${width}
${prefix}13 vout1 vb1 n15 vss ${nmos} ${width}
${prefix}14 n9 n13 ib1 vss ${nmos} ${width}
${prefix}15 n12 n11 ib1 vss ${nmos} ${width}
.model external_npn npn is=1e-15 bf=100 eg=1.11 xti=3
.ends blk_at_0861
