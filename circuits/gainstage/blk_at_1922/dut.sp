* Adapted from Analog Circuits SKY130. analogtobi_1922, core. See docs/blocks.md.
.subckt blk_at_1922 vb1 vdd vin1 vin2 vout1 vss
${prefix}1 vout1 vin1 n10 vss ${nmos} ${width}
${prefix}2 n7 vin2 n10 vss ${nmos} ${width}
${prefix}3 n10 n8 vss vss ${nmos} ${width}
${prefix}4 vout1 n7 vdd vdd ${pmos} ${mir}
${prefix}5 n7 n7 vdd vdd ${pmos} ${mir}
${prefix}6 n7 n8 vss vss ${nmos} ${width}
${prefix}7 n8 n8 vss vss ${nmos} ${width}
${prefix}8 n7 n7 vdd vdd ${pmos} ${mir}
${prefix}9 n8 n9 vdd vdd ${pmos} ${mir}
${prefix}10 n9 vb1 vss vss ${nmos} ${width}
${prefix}11 n6 vb1 vss vss ${nmos} ${width}
${prefix}12 n9 n9 vdd vdd ${pmos} ${mir}
${prefix}13 vb1 n9 vdd vdd ${pmos} ${mir}
R14 vb1 n6 10k
.ends blk_at_1922
