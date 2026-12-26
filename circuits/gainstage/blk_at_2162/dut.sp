* Adapted from Analog Circuits SKY130. analogtobi_2162, core. See docs/blocks.md.
.subckt blk_at_2162 vb1 vb2 vdd vin1 vin2 vout1 vss
${prefix}1 vout1 n10 vss vss ${nmos} ${width}
${prefix}2 n10 n10 vss vss ${nmos} ${width}
${prefix}3 vout1 vin2 n7 n11 ${pmos} ${mir}
${prefix}4 n10 vin1 n7 n11 ${pmos} ${mir}
${prefix}5 n7 n8 vdd vdd ${pmos} ${mir}
${prefix}6 vb1 vb1 vss vss ${nmos} ${width}
${prefix}7 n8 n12 vss vss ${nmos} ${width}
${prefix}8 n12 n12 vss vss ${nmos} ${width}
${prefix}9 vb1 n8 vdd vdd ${pmos} ${mir}
${prefix}10 n8 n8 vdd vdd ${pmos} ${mir}
${prefix}11 n12 n9 vdd vdd ${pmos} ${mir}
R12 vb2 vss 10k
${prefix}13 n9 n10 vb2 vss ${nmos} ${width}
${prefix}14 n10 vb2 vss vss ${nmos} ${width}
${prefix}15 n9 n9 vdd vdd ${pmos} ${mir}
${prefix}16 n10 n9 vdd vdd ${pmos} ${mir}
.ends blk_at_2162
