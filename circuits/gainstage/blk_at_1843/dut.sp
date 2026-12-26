* Adapted from Analog Circuits SKY130. analogtobi_1843, core. See docs/blocks.md.
.subckt blk_at_1843 vb1 vb2 vdd vin1 vin2 vout1 vss
${prefix}1 n14 n14 vss vss ${nmos} ${width}
${prefix}2 vout1 n14 vss vss ${nmos} ${width}
${prefix}3 n12 vin1 n11 vss ${nmos} ${width}
${prefix}4 n10 vin2 n11 vss ${nmos} ${width}
${prefix}5 n11 n8 vss vss ${nmos} ${width}
${prefix}6 n14 n10 vdd vdd ${pmos} ${mir}
${prefix}7 vout1 n12 vdd vdd ${pmos} ${mir}
${prefix}8 n12 n12 vdd vdd ${pmos} ${mir}
${prefix}9 n10 n10 vdd vdd ${pmos} ${mir}
${prefix}10 n8 n8 vss vss ${nmos} ${width}
${prefix}11 vb1 n13 vss vss ${nmos} ${width}
${prefix}12 n13 n13 vss vss ${nmos} ${width}
${prefix}13 n8 vb1 vdd vdd ${pmos} ${mir}
${prefix}14 vb1 vb1 vdd vdd ${pmos} ${mir}
${prefix}15 n13 n9 vdd vdd ${pmos} ${mir}
${prefix}16 n9 vb2 vss vss ${nmos} ${width}
${prefix}17 n7 vb2 vss vss ${nmos} ${width}
${prefix}18 n9 n9 vdd vdd ${pmos} ${mir}
${prefix}19 vb2 n9 vdd vdd ${pmos} ${mir}
R20 vb2 n7 10k
.ends blk_at_1843
