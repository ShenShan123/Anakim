* Adapted from Analog Circuits SKY130. analogtobi_1887, core. See docs/blocks.md.
.subckt blk_at_1887 vb1 vb2 vdd vin1 vin2 vout1 vss
${prefix}1 vout1 n12 vdd vdd ${pmos} ${mir}
${prefix}2 n12 n12 vdd vdd ${pmos} ${mir}
${prefix}3 n15 vin2 n10 n13 ${pmos} ${mir}
${prefix}4 n11 vin1 n10 n13 ${pmos} ${mir}
${prefix}5 n10 n8 vdd vdd ${pmos} ${mir}
${prefix}6 vout1 n15 vss vss ${nmos} ${width}
${prefix}7 n12 n11 vss vss ${nmos} ${width}
${prefix}8 n15 n15 vss vss ${nmos} ${width}
${prefix}9 n11 n11 vss vss ${nmos} ${width}
${prefix}10 vb1 vb1 vss vss ${nmos} ${width}
${prefix}11 n8 n14 vss vss ${nmos} ${width}
${prefix}12 n14 n14 vss vss ${nmos} ${width}
${prefix}13 vb1 n8 vdd vdd ${pmos} ${mir}
${prefix}14 n8 n8 vdd vdd ${pmos} ${mir}
${prefix}15 n14 n9 vdd vdd ${pmos} ${mir}
${prefix}16 n9 vb2 vss vss ${nmos} ${width}
${prefix}17 n7 vb2 vss vss ${nmos} ${width}
${prefix}18 n9 n9 vdd vdd ${pmos} ${mir}
${prefix}19 vb2 n9 vdd vdd ${pmos} ${mir}
R20 vb2 n7 10k
.ends blk_at_1887
