* Adapted from Analog Circuits SKY130. analogtobi_0961, core. See docs/blocks.md.
.subckt blk_at_0961 ib1 vdd vin1 vout1 vss
${prefix}1 ib1 ib1 vdd vdd ${pmos} ${mir}
${prefix}2 vout1 ib1 vdd vdd ${pmos} ${mir}
${prefix}3 vout1 vout1 vdd vdd ${pmos} ${mir}
${prefix}4 vout1 vin1 vss vss ${nmos} ${width}
.ends blk_at_0961
