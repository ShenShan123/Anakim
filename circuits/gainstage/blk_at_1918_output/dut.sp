* Adapted from Analog Circuits SKY130. analogtobi_1918, output. See docs/blocks.md.
.subckt blk_at_1918_output vb1 vdd vin1 vin2 vout1 vss
${prefix}1 n7 vin1 n14 vss ${nmos} ${width}
${prefix}2 n10 vin2 n14 vss ${nmos} ${width}
${prefix}3 n14 n11 vss vss ${nmos} ${width}
${prefix}4 n7 n10 vdd vdd ${pmos} ${mir}
${prefix}5 n10 n10 vdd vdd ${pmos} ${mir}
${prefix}6 n10 n11 vss vss ${nmos} ${width}
${prefix}7 n11 n11 vss vss ${nmos} ${width}
${prefix}8 n15 n12 vss vss ${nmos} ${width}
${prefix}9 n10 n10 vdd vdd ${pmos} ${mir}
${prefix}10 n11 n15 vdd vdd ${pmos} ${mir}
${prefix}11 n15 n15 vdd vdd ${pmos} ${mir}
${prefix}12 n9 n9 vss vss ${nmos} ${width}
${prefix}13 n13 n9 vss vss ${nmos} ${width}
${prefix}14 vb1 n12 n13 vss ${nmos} ${width}
${prefix}15 n12 n12 vss vss ${nmos} ${width}
${prefix}16 n9 vb1 vdd vdd ${pmos} ${mir}
${prefix}17 vb1 vb1 vdd vdd ${pmos} ${mir}
${prefix}18 n12 vb1 vdd vdd ${pmos} ${mir}
${prefix}19 vss n6 vout1 vss ${nmos} ${width}
${prefix}20 n6 n8 vdd vdd ${pmos} ${mir}
${prefix}21 n6 n8 vss vss ${nmos} ${width}
${prefix}22 vdd n6 vout1 vdd ${pmos} ${mir}
R23 n7 n8 10k
R24 n8 n6 10k
R25 n6 vout1 10k
.ends blk_at_1918_output
