* Adapted from Analog Circuits SKY130. analogtobi_2173, core. See docs/blocks.md.
.subckt blk_at_2173 vb1 vb2 vb3 vdd vin1 vin2 vout1 vss
${prefix}1 vout1 vin1 n12 vss ${nmos} ${width}
${prefix}2 n13 vin2 n12 vss ${nmos} ${width}
${prefix}3 n12 vb1 vss vss ${nmos} ${width}
${prefix}4 n13 n10 n9 vdd ${pmos} ${mir}
${prefix}5 vout1 n10 n8 vdd ${pmos} ${mir}
${prefix}6 n8 n13 vdd vdd ${pmos} ${mir}
${prefix}7 n9 n13 vdd vdd ${pmos} ${mir}
${prefix}8 n10 n11 vss vss ${nmos} ${width}
${prefix}9 n10 n10 vb2 vdd ${pmos} ${mir}
${prefix}10 vb2 vb2 vdd vdd ${pmos} ${mir}
${prefix}11 n8 n8 vss vss ${nmos} ${width}
${prefix}12 n14 n8 vss vss ${nmos} ${width}
${prefix}13 vb3 n11 n14 vss ${nmos} ${width}
${prefix}14 n11 n11 vss vss ${nmos} ${width}
${prefix}15 n8 vb3 vdd vdd ${pmos} ${mir}
${prefix}16 vb3 vb3 vdd vdd ${pmos} ${mir}
${prefix}17 n11 vb3 vdd vdd ${pmos} ${mir}
.ends blk_at_2173
