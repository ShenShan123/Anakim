* Adapted from Analog Circuits SKY130. analogtobi_2019, core. See docs/blocks.md.
.subckt blk_at_2019 vb1 vb2 vdd vin1 vin2 vout1 vss
${prefix}1 vout1 vin2 n9 n13 ${pmos} ${mir}
${prefix}2 n10 vin1 n9 n13 ${pmos} ${mir}
${prefix}3 n9 n7 vdd vdd ${pmos} ${mir}
${prefix}4 vout1 n12 n15 vss ${nmos} ${width}
${prefix}5 n10 n12 n14 vss ${nmos} ${width}
${prefix}6 n15 n10 vss vss ${nmos} ${width}
${prefix}7 n14 n10 vss vss ${nmos} ${width}
${prefix}8 n7 vb1 vss vss ${nmos} ${width}
${prefix}9 vb1 vb1 vss vss ${nmos} ${width}
${prefix}10 n7 n7 vdd vdd ${pmos} ${mir}
${prefix}11 vb1 n8 vdd vdd ${pmos} ${mir}
${prefix}12 n8 n8 vdd vdd ${pmos} ${mir}
${prefix}13 vb2 n8 vdd vdd ${pmos} ${mir}
R14 n11 vss 10k
${prefix}15 vb2 vb2 vss vss ${nmos} ${width}
${prefix}16 n8 vb2 n11 vss ${nmos} ${width}
.ends blk_at_2019
