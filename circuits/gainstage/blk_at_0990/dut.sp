* Adapted from Analog Circuits SKY130. analogtobi_0990, core. See docs/blocks.md.
.subckt blk_at_0990 vdd vin1 vin2 vout1 vss
${prefix}1 n7 n10 n8 vdd ${pmos} ${mir}
${prefix}2 n9 n10 n6 vdd ${pmos} ${mir}
${prefix}3 vout1 n8 vdd vdd ${pmos} ${mir}
${prefix}4 n8 n6 vdd vdd ${pmos} ${mir}
${prefix}5 n6 n6 vdd vdd ${pmos} ${mir}
${prefix}6 n11 n11 vdd vdd ${pmos} ${mir}
${prefix}7 vout1 n10 vss vss ${nmos} ${width}
${prefix}8 n10 n10 vss vss ${nmos} ${width}
${prefix}9 n5 n10 vss vss ${nmos} ${width}
${prefix}10 n9 vin1 n5 vss ${nmos} ${width}
${prefix}11 n7 vin2 n5 vss ${nmos} ${width}
${prefix}12 n11 n11 n10 vss ${nmos} ${width}
C13 vout1 vss 1p
C14 vout1 n7 1p
.ends blk_at_0990
