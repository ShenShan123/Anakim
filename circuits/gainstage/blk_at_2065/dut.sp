* Adapted from Analog Circuits SKY130. analogtobi_2065, core. See docs/blocks.md.
.subckt blk_at_2065 vb1 vb2 vb3 vdd vin1 vin2 vout1 vss
${prefix}1 vout1 n10 vss vss ${nmos} ${width}
${prefix}2 n8 vin1 n13 vss ${nmos} ${width}
${prefix}3 n9 vin2 n13 vss ${nmos} ${width}
${prefix}4 n13 n10 vss vss ${nmos} ${width}
${prefix}5 n8 n9 vdd vdd ${pmos} ${mir}
${prefix}6 n9 n9 vdd vdd ${pmos} ${mir}
${prefix}7 vout1 n8 vdd vdd ${pmos} ${mir}
C8 vout1 n8 1p
${prefix}9 vb1 n10 vss vss ${nmos} ${width}
${prefix}10 n10 n10 vss vss ${nmos} ${width}
${prefix}11 vb1 vb1 vdd vdd ${pmos} ${mir}
${prefix}12 n10 n11 vdd vdd ${pmos} ${mir}
${prefix}13 n11 vb3 vb2 vss ${nmos} ${width}
${prefix}14 vb3 vb2 vss vss ${nmos} ${width}
${prefix}15 vb2 n12 vss vss ${nmos} ${width}
${prefix}16 n12 n12 vss vss ${nmos} ${width}
${prefix}17 n11 n11 vdd vdd ${pmos} ${mir}
${prefix}18 vb3 n11 vdd vdd ${pmos} ${mir}
${prefix}19 n12 n11 vdd vdd ${pmos} ${mir}
.ends blk_at_2065
