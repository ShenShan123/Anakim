* Adapted from Analog Circuits SKY130. analogtobi_2049, output. See docs/blocks.md.
.subckt blk_at_2049_output vb1 vdd vin1 vin2 vout1 vss
${prefix}1 n7 n11 vss vss ${nmos} ${width}
${prefix}2 n9 vin1 n13 vss ${nmos} ${width}
${prefix}3 n10 vin2 n13 vss ${nmos} ${width}
${prefix}4 n13 n11 vss vss ${nmos} ${width}
${prefix}5 n9 n10 vdd vdd ${pmos} ${mir}
${prefix}6 n10 n10 vdd vdd ${pmos} ${mir}
${prefix}7 n7 n9 vdd vdd ${pmos} ${mir}
C8 n7 n9 1p
${prefix}9 vb1 n11 vss vss ${nmos} ${width}
${prefix}10 n11 n11 vss vss ${nmos} ${width}
${prefix}11 n15 n12 vss vss ${nmos} ${width}
${prefix}12 vb1 vb1 vdd vdd ${pmos} ${mir}
${prefix}13 n11 n15 vdd vdd ${pmos} ${mir}
${prefix}14 n15 n15 vdd vdd ${pmos} ${mir}
R15 vdd n12 10k
${prefix}16 n14 n12 vss vss ${nmos} ${width}
${prefix}17 n12 n12 vss vss ${nmos} ${width}
${prefix}18 n14 n14 vdd vdd ${pmos} ${mir}
${prefix}19 n12 n14 vdd vdd ${pmos} ${mir}
${prefix}20 vss n6 vout1 vss ${nmos} ${width}
${prefix}21 n6 n8 vdd vdd ${pmos} ${mir}
${prefix}22 n6 n8 vss vss ${nmos} ${width}
${prefix}23 vdd n6 vout1 vdd ${pmos} ${mir}
R24 n7 n8 10k
R25 n8 n6 10k
R26 n6 vout1 10k
.ends blk_at_2049_output
