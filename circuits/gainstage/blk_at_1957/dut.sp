* Adapted from Analog Circuits SKY130. analogtobi_1957, core. See docs/blocks.md.
.subckt blk_at_1957 vb1 vdd vin1 vin2 vout1 vss
${prefix}1 vout1 vin1 n9 vss ${nmos} ${width}
${prefix}2 n8 vin2 n9 vss ${nmos} ${width}
${prefix}3 n9 n6 vss vss ${nmos} ${width}
${prefix}4 n8 n10 n11 vdd ${pmos} ${mir}
${prefix}5 vout1 n10 n12 vdd ${pmos} ${mir}
${prefix}6 n12 n8 vdd vdd ${pmos} ${mir}
${prefix}7 n11 n8 vdd vdd ${pmos} ${mir}
${prefix}8 vb1 n6 vss vss ${nmos} ${width}
${prefix}9 n6 n6 vss vss ${nmos} ${width}
${prefix}10 n14 n7 vss vss ${nmos} ${width}
${prefix}11 vb1 vb1 vdd vdd ${pmos} ${mir}
${prefix}12 n6 n14 vdd vdd ${pmos} ${mir}
${prefix}13 n14 n14 vdd vdd ${pmos} ${mir}
R14 vdd n7 10k
${prefix}15 n13 n7 vss vss ${nmos} ${width}
${prefix}16 n7 n7 vss vss ${nmos} ${width}
${prefix}17 n13 n13 vdd vdd ${pmos} ${mir}
${prefix}18 n7 n13 vdd vdd ${pmos} ${mir}
.ends blk_at_1957
