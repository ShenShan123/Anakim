* Adapted from Analog Circuits SKY130. analogtobi_0969, core. See docs/blocks.md.
.subckt blk_at_0969 ib1 vdd vin1 vout1 vss
${prefix}1 vout1 ib1 vdd vdd ${pmos} ${mir}
${prefix}2 n6 ib1 vdd vdd ${pmos} ${mir}
${prefix}3 n5 ib1 vdd vdd ${pmos} ${mir}
${prefix}4 ib1 ib1 vdd vdd ${pmos} ${mir}
${prefix}5 n5 n5 vss vss ${nmos} ${width}
${prefix}6 n6 vin1 vss vss ${nmos} ${width}
${prefix}7 vout1 n5 n6 vss ${nmos} ${width}
.ends blk_at_0969
