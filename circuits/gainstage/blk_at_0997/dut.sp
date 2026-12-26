* Adapted from Analog Circuits SKY130. analogtobi_0997, core. See docs/blocks.md.
.subckt blk_at_0997 ib1 vdd vin1 vout1 vss
${prefix}1 vout1 n8 vdd vdd ${pmos} ${mir}
${prefix}2 n8 n8 vdd vdd ${pmos} ${mir}
${prefix}3 n6 n6 vdd vdd ${pmos} ${mir}
${prefix}4 n5 n6 vdd vdd ${pmos} ${mir}
${prefix}5 vout1 n5 vss vss ${nmos} ${width}
${prefix}6 n5 n5 vss vss ${nmos} ${width}
${prefix}7 ib1 ib1 vss vss ${nmos} ${width}
${prefix}8 n7 ib1 vss vss ${nmos} ${width}
${prefix}9 n8 vin1 n7 vss ${nmos} ${width}
${prefix}10 n6 vout1 n7 vss ${nmos} ${width}
C11 vout1 vss 1p
.ends blk_at_0997
