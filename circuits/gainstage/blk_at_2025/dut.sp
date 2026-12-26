* Adapted from Analog Circuits SKY130. analogtobi_2025, core. See docs/blocks.md.
.subckt blk_at_2025 vb1 vb2 vdd vin1 vin2 vout1 vss
${prefix}1 vout1 vin2 n9 n12 ${pmos} ${mir}
${prefix}2 n10 vin1 n9 n12 ${pmos} ${mir}
${prefix}3 n9 n7 vdd vdd ${pmos} ${mir}
${prefix}4 vout1 n11 n14 vss ${nmos} ${width}
${prefix}5 n10 n11 n13 vss ${nmos} ${width}
${prefix}6 n14 n10 vss vss ${nmos} ${width}
${prefix}7 n13 n10 vss vss ${nmos} ${width}
${prefix}8 vb1 vb1 vss vss ${nmos} ${width}
${prefix}9 n7 n15 vss vss ${nmos} ${width}
${prefix}10 n15 n15 vss vss ${nmos} ${width}
${prefix}11 vb1 n7 vdd vdd ${pmos} ${mir}
${prefix}12 n7 n7 vdd vdd ${pmos} ${mir}
${prefix}13 n15 n8 vdd vdd ${pmos} ${mir}
${prefix}14 n8 vb2 vss vss ${nmos} ${width}
${prefix}15 vb2 vb2 vss vss ${nmos} ${width}
${prefix}16 n8 n8 vdd vdd ${pmos} ${mir}
${prefix}17 vb2 n8 vdd vdd ${pmos} ${mir}
.ends blk_at_2025
