* Adapted from Analog Circuits SKY130. analogtobi_2006, core. See docs/blocks.md.
.subckt blk_at_2006 vb1 vdd vin1 vin2 vout1 vss
${prefix}1 vout1 vin2 n9 n12 ${pmos} ${mir}
${prefix}2 n10 vin1 n9 n12 ${pmos} ${mir}
${prefix}3 n9 n7 vdd vdd ${pmos} ${mir}
${prefix}4 vout1 n11 n14 vss ${nmos} ${width}
${prefix}5 n10 n11 n13 vss ${nmos} ${width}
${prefix}6 n14 n10 vss vss ${nmos} ${width}
${prefix}7 n13 n10 vss vss ${nmos} ${width}
${prefix}8 n7 n8 vss vss ${nmos} ${width}
${prefix}9 n7 n7 vdd vdd ${pmos} ${mir}
${prefix}10 vb1 n8 vss vss ${nmos} ${width}
${prefix}11 n6 n8 vss vss ${nmos} ${width}
${prefix}12 vb1 vb1 vdd vdd ${pmos} ${mir}
${prefix}13 n8 vb1 vdd vdd ${pmos} ${mir}
R14 n8 n6 10k
.ends blk_at_2006
