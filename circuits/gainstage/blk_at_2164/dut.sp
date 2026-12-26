* Adapted from Analog Circuits SKY130. analogtobi_2164, core. See docs/blocks.md.
.subckt blk_at_2164 vb1 vb2 vb3 vdd vin1 vin2 vout1 vss
${prefix}1 vout1 n11 vss vss ${nmos} ${width}
${prefix}2 n11 n11 vss vss ${nmos} ${width}
${prefix}3 vout1 vin2 n8 n12 ${pmos} ${mir}
${prefix}4 n11 vin1 n8 n12 ${pmos} ${mir}
${prefix}5 n8 n9 vdd vdd ${pmos} ${mir}
${prefix}6 vb1 vb1 vss vss ${nmos} ${width}
${prefix}7 n9 n14 vss vss ${nmos} ${width}
${prefix}8 n14 n14 vss vss ${nmos} ${width}
${prefix}9 vb1 n9 vdd vdd ${pmos} ${mir}
${prefix}10 n9 n9 vdd vdd ${pmos} ${mir}
${prefix}11 n14 n10 vdd vdd ${pmos} ${mir}
${prefix}12 n10 vb3 vb2 vss ${nmos} ${width}
${prefix}13 vb3 vb2 vss vss ${nmos} ${width}
${prefix}14 vb2 n13 vss vss ${nmos} ${width}
${prefix}15 n13 n13 vss vss ${nmos} ${width}
${prefix}16 n10 n10 vdd vdd ${pmos} ${mir}
${prefix}17 vb3 n10 vdd vdd ${pmos} ${mir}
${prefix}18 n13 n10 vdd vdd ${pmos} ${mir}
.ends blk_at_2164
