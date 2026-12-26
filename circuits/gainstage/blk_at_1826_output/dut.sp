* Adapted from Analog Circuits SKY130. analogtobi_1826, output. See docs/blocks.md.
.subckt blk_at_1826_output vb1 vdd vin1 vin2 vout1 vss
${prefix}1 n15 n15 vss vss ${nmos} ${width}
${prefix}2 n7 n15 vss vss ${nmos} ${width}
${prefix}3 n14 vin1 n13 vss ${nmos} ${width}
${prefix}4 n12 vin2 n13 vss ${nmos} ${width}
${prefix}5 n13 n10 vss vss ${nmos} ${width}
${prefix}6 n15 n12 vdd vdd ${pmos} ${mir}
${prefix}7 n7 n14 vdd vdd ${pmos} ${mir}
${prefix}8 n14 n14 vdd vdd ${pmos} ${mir}
${prefix}9 n12 n12 vdd vdd ${pmos} ${mir}
${prefix}10 vb1 n10 vss vss ${nmos} ${width}
${prefix}11 n10 n10 vss vss ${nmos} ${width}
${prefix}12 n16 n11 vss vss ${nmos} ${width}
${prefix}13 vb1 vb1 vdd vdd ${pmos} ${mir}
${prefix}14 n10 n16 vdd vdd ${pmos} ${mir}
${prefix}15 n16 n16 vdd vdd ${pmos} ${mir}
${prefix}16 n11 n11 vss vss ${nmos} ${width}
${prefix}17 n9 n11 vss vss ${nmos} ${width}
${prefix}18 n11 n9 vdd vdd ${pmos} ${mir}
R19 vdd n11 10k
R20 vdd n9 10k
${prefix}21 vss n6 vout1 vss ${nmos} ${width}
${prefix}22 n6 n8 vdd vdd ${pmos} ${mir}
${prefix}23 n6 n8 vss vss ${nmos} ${width}
${prefix}24 vdd n6 vout1 vdd ${pmos} ${mir}
R25 n7 n8 10k
R26 n8 n6 10k
R27 n6 vout1 10k
.ends blk_at_1826_output
