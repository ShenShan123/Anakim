* Adapted from Analog Circuits SKY130. analogtobi_2021, core. See docs/blocks.md.
.subckt blk_at_2021 vb1 vb2 vb3 vdd vin1 vin2 vout1 vss
${prefix}1 vout1 vin2 n10 n14 ${pmos} ${mir}
${prefix}2 n11 vin1 n10 n14 ${pmos} ${mir}
${prefix}3 n10 n8 vdd vdd ${pmos} ${mir}
${prefix}4 vout1 n13 n16 vss ${nmos} ${width}
${prefix}5 n11 n13 n15 vss ${nmos} ${width}
${prefix}6 n16 n11 vss vss ${nmos} ${width}
${prefix}7 n15 n11 vss vss ${nmos} ${width}
${prefix}8 n8 vb1 vss vss ${nmos} ${width}
${prefix}9 vb1 vb1 vss vss ${nmos} ${width}
${prefix}10 n8 n8 vdd vdd ${pmos} ${mir}
${prefix}11 vb1 n9 vdd vdd ${pmos} ${mir}
${prefix}12 n9 vb3 vb2 vss ${nmos} ${width}
${prefix}13 vb3 vb2 vss vss ${nmos} ${width}
${prefix}14 vb2 n12 vss vss ${nmos} ${width}
${prefix}15 n12 n12 vss vss ${nmos} ${width}
${prefix}16 n9 n9 vdd vdd ${pmos} ${mir}
${prefix}17 vb3 n9 vdd vdd ${pmos} ${mir}
${prefix}18 n12 n9 vdd vdd ${pmos} ${mir}
.ends blk_at_2021
