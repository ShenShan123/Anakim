* Adapted from Analog Circuits SKY130. analogtobi_1410, core. See docs/blocks.md.
.subckt blk_at_1410 vcont1 vcont2 vcont3 vdd vin1 vout1 vss
${prefix}1 n14 n14 vss vss ${nmos} ${width}
${prefix}2 n13 n14 vss vss ${nmos} ${width}
${prefix}3 n13 n13 n12 vss ${nmos} ${width}
${prefix}4 n10 n11 n12 vss ${nmos} ${width}
${prefix}5 n12 n8 vss vss ${nmos} ${width}
${prefix}6 n14 n10 vdd vdd ${pmos} ${mir}
${prefix}7 n13 n13 vdd vdd ${pmos} ${mir}
${prefix}8 n13 n13 vdd vdd ${pmos} ${mir}
${prefix}9 n10 n10 vdd vdd ${pmos} ${mir}
${prefix}10 n8 n8 vss vss ${nmos} ${width}
${prefix}11 n8 n9 vdd vdd ${pmos} ${mir}
R12 n9 vss 10k
${prefix}13 n9 n9 vdd vdd ${pmos} ${mir}
C14 vout1 vss 1p
C15 vin1 vss 1p
${prefix}16 n11 n13 vout1 vout1 ${pmos} ${mir}
${prefix}17 n7 vcont1 vin1 vin1 ${pmos} ${mir}
${prefix}18 n11 vcont3 vss vss ${nmos} ${width}
${prefix}19 n7 vcont2 vss vss ${nmos} ${width}
L20 n7 n11 1u
.ends blk_at_1410
