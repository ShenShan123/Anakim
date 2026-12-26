* Adapted from Analog Circuits SKY130. analogtobi_0287, core. See docs/blocks.md.
.subckt blk_at_0287 ib1 vb1 vdd vin1 vout1 vss
${prefix}1 vout1 vb1 n8 vss ${nmos} ${width}
${prefix}2 n6 vb1 n10 vss ${nmos} ${width}
${prefix}3 n8 vout1 ib1 vss ${nmos} ${width}
${prefix}4 n10 vin1 ib1 vss ${nmos} ${width}
${prefix}5 n9 n7 vdd vdd ${pmos} ${mir}
${prefix}6 n7 n7 vdd vdd ${pmos} ${mir}
${prefix}7 vout1 n6 n9 vdd ${pmos} ${mir}
${prefix}8 n6 n6 n7 vdd ${pmos} ${mir}
.ends blk_at_0287
