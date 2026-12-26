* Adapted from Analog Circuits SKY130. analogtobi_0284, core. See docs/blocks.md.
.subckt blk_at_0284 ib1 vdd vin1 vout1 vss
${prefix}1 vout1 vout1 ib1 vss ${nmos} ${width}
${prefix}2 n5 vin1 ib1 vss ${nmos} ${width}
${prefix}3 vout1 n5 vdd vdd ${pmos} ${mir}
${prefix}4 n5 n5 vdd vdd ${pmos} ${mir}
.ends blk_at_0284
