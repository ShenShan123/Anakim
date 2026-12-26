* Adapted from Analog Circuits SKY130. analogtobi_0964, core. See docs/blocks.md.
.subckt blk_at_0964 ib1 vdd vin1 vin2 vout1 vss
${prefix}1 vout1 ib1 vdd vdd ${pmos} ${mir}
${prefix}2 n7 ib1 vdd vdd ${pmos} ${mir}
${prefix}3 n6 ib1 vdd vdd ${pmos} ${mir}
${prefix}4 ib1 ib1 vdd vdd ${pmos} ${mir}
${prefix}5 vout1 n7 vss vss ${nmos} ${width}
${prefix}6 n7 n7 vss vss ${nmos} ${width}
${prefix}7 n6 n6 vss vss ${nmos} ${width}
${prefix}8 n8 n6 vss vss ${nmos} ${width}
${prefix}9 vout1 vin2 n8 vss ${nmos} ${width}
${prefix}10 n7 vin1 n8 vss ${nmos} ${width}
.ends blk_at_0964
