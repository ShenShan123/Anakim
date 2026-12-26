* Adapted from Analog Circuits SKY130. analogtobi_2065, output. See docs/blocks.md.
.subckt blk_at_2065_output vb1 vb2 vb3 vdd vin1 vin2 vout1 vss
${prefix}1 n9 n13 vss vss ${nmos} ${width}
${prefix}2 n11 vin1 n16 vss ${nmos} ${width}
${prefix}3 n12 vin2 n16 vss ${nmos} ${width}
${prefix}4 n16 n13 vss vss ${nmos} ${width}
${prefix}5 n11 n12 vdd vdd ${pmos} ${mir}
${prefix}6 n12 n12 vdd vdd ${pmos} ${mir}
${prefix}7 n9 n11 vdd vdd ${pmos} ${mir}
C8 n9 n11 1p
${prefix}9 vb1 n13 vss vss ${nmos} ${width}
${prefix}10 n13 n13 vss vss ${nmos} ${width}
${prefix}11 vb1 vb1 vdd vdd ${pmos} ${mir}
${prefix}12 n13 n14 vdd vdd ${pmos} ${mir}
${prefix}13 n14 vb3 vb2 vss ${nmos} ${width}
${prefix}14 vb3 vb2 vss vss ${nmos} ${width}
${prefix}15 vb2 n15 vss vss ${nmos} ${width}
${prefix}16 n15 n15 vss vss ${nmos} ${width}
${prefix}17 n14 n14 vdd vdd ${pmos} ${mir}
${prefix}18 vb3 n14 vdd vdd ${pmos} ${mir}
${prefix}19 n15 n14 vdd vdd ${pmos} ${mir}
${prefix}20 vss n8 vout1 vss ${nmos} ${width}
${prefix}21 n8 n10 vdd vdd ${pmos} ${mir}
${prefix}22 n8 n10 vss vss ${nmos} ${width}
${prefix}23 vdd n8 vout1 vdd ${pmos} ${mir}
R24 n9 n10 10k
R25 n10 n8 10k
R26 n8 vout1 10k
.ends blk_at_2065_output
