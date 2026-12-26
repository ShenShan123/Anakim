* Adapted from Analog Circuits SKY130. analogtobi_0989, core. See docs/blocks.md.
.subckt blk_at_0989 ib1 vdd vin1 vin2 vout1 vss
${prefix}1 vout1 ib1 vdd vdd ${pmos} ${mir}
${prefix}2 n8 ib1 vdd vdd ${pmos} ${mir}
${prefix}3 n9 ib1 vdd vdd ${pmos} ${mir}
${prefix}4 n6 ib1 vdd vdd ${pmos} ${mir}
${prefix}5 ib1 ib1 vdd vdd ${pmos} ${mir}
${prefix}6 vout1 n9 vss vss ${nmos} ${width}
${prefix}7 n9 n8 vss vss ${nmos} ${width}
${prefix}8 n8 n8 vss vss ${nmos} ${width}
${prefix}9 n7 n6 vss vss ${nmos} ${width}
${prefix}10 n6 n6 vss vss ${nmos} ${width}
${prefix}11 n8 vin2 n7 vss ${nmos} ${width}
${prefix}12 n9 vin1 n7 vss ${nmos} ${width}
C13 vout1 vss 1p
C14 vout1 n9 1p
.ends blk_at_0989
