* Adapted from Analog Circuits SKY130. analogtobi_2023, core. See docs/blocks.md.
.subckt blk_at_2023 vb1 vb2 vdd vin1 vin2 vout1 vss
${prefix}1 vout1 vin2 n9 n13 ${pmos} ${mir}
${prefix}2 n11 vin1 n9 n13 ${pmos} ${mir}
${prefix}3 n9 n7 vdd vdd ${pmos} ${mir}
${prefix}4 vout1 n12 n15 vss ${nmos} ${width}
${prefix}5 n11 n12 n14 vss ${nmos} ${width}
${prefix}6 n15 n11 vss vss ${nmos} ${width}
${prefix}7 n14 n11 vss vss ${nmos} ${width}
${prefix}8 vb1 vb1 vss vss ${nmos} ${width}
${prefix}9 n7 n16 vss vss ${nmos} ${width}
${prefix}10 n16 n16 vss vss ${nmos} ${width}
${prefix}11 vb1 n7 vdd vdd ${pmos} ${mir}
${prefix}12 n7 n7 vdd vdd ${pmos} ${mir}
${prefix}13 n16 n8 vdd vdd ${pmos} ${mir}
R14 vb2 vss 10k
${prefix}15 n8 n10 vb2 vss ${nmos} ${width}
${prefix}16 n10 vb2 vss vss ${nmos} ${width}
${prefix}17 n8 n8 vdd vdd ${pmos} ${mir}
${prefix}18 n10 n8 vdd vdd ${pmos} ${mir}
.ends blk_at_2023
