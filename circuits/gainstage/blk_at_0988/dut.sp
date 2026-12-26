* Adapted from Analog Circuits SKY130. analogtobi_0988, core. See docs/blocks.md.
.subckt blk_at_0988 vb1 vdd vin1 vin2 vout1 vss
${prefix}1 n9 n9 n8 n8 ${pmos} ${mir}
${prefix}2 vout1 n8 vdd vdd ${pmos} ${mir}
${prefix}3 n10 n10 vdd vdd ${pmos} ${mir}
${prefix}4 n8 n10 vdd vdd ${pmos} ${mir}
${prefix}5 n8 n7 vdd vdd ${pmos} ${mir}
${prefix}6 n7 n7 vdd vdd ${pmos} ${mir}
${prefix}7 vout1 vb1 vss vss ${nmos} ${width}
${prefix}8 n10 vb1 vss vss ${nmos} ${width}
${prefix}9 n9 vb1 vss vss ${nmos} ${width}
${prefix}10 n6 vb1 vss vss ${nmos} ${width}
${prefix}11 n8 vin1 n6 vss ${nmos} ${width}
${prefix}12 n7 vin2 n6 vss ${nmos} ${width}
C13 vout1 vss 1p
C14 vout1 n9 1p
.ends blk_at_0988
