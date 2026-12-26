* Adapted from Analog Circuits SKY130. analogtobi_0968, core. See docs/blocks.md.
.subckt blk_at_0968 ib1 ib2 vdd vin1 vout1 vss
${prefix}1 vout1 ib2 n7 vdd ${pmos} ${mir}
${prefix}2 ib2 ib2 n6 vdd ${pmos} ${mir}
${prefix}3 n7 n6 vdd vdd ${pmos} ${mir}
${prefix}4 n6 n6 vdd vdd ${pmos} ${mir}
${prefix}5 n9 n9 vss vss ${nmos} ${width}
${prefix}6 ib1 ib1 n9 vss ${nmos} ${width}
${prefix}7 n8 vin1 vss vss ${nmos} ${width}
${prefix}8 vout1 ib1 n8 vss ${nmos} ${width}
.ends blk_at_0968
