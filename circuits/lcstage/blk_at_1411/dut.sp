* Adapted from Analog Circuits SKY130. analogtobi_1411, core. See docs/blocks.md.
.subckt blk_at_1411 vcont1 vcont2 vcont3 vdd vin1 vout1 vss
${prefix}1 n15 n15 vss vss ${nmos} ${width}
${prefix}2 n13 n15 vss vss ${nmos} ${width}
${prefix}3 n13 n13 n12 vss ${nmos} ${width}
${prefix}4 n10 n11 n12 vss ${nmos} ${width}
${prefix}5 n12 n8 vss vss ${nmos} ${width}
${prefix}6 n15 n10 vdd vdd ${pmos} ${mir}
${prefix}7 n13 n13 vdd vdd ${pmos} ${mir}
${prefix}8 n13 n13 vdd vdd ${pmos} ${mir}
${prefix}9 n10 n10 vdd vdd ${pmos} ${mir}
${prefix}10 n8 n8 vss vss ${nmos} ${width}
${prefix}11 n8 n9 vdd vdd ${pmos} ${mir}
R12 vdd n14 10k
R13 n9 vss 10k
${prefix}14 n9 n9 n14 vdd ${pmos} ${mir}
C15 vout1 vss 1p
C16 vin1 vss 1p
${prefix}17 n11 n13 vout1 vout1 ${pmos} ${mir}
${prefix}18 n7 vcont1 vin1 vin1 ${pmos} ${mir}
${prefix}19 n11 vcont3 vss vss ${nmos} ${width}
${prefix}20 n7 vcont2 vss vss ${nmos} ${width}
L21 n7 n11 1u
.ends blk_at_1411
