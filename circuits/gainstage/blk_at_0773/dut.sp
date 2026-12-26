* Adapted from Analog Circuits SKY130. analogtobi_0773, core. See docs/blocks.md.
.subckt blk_at_0773 vcont1 vcont2 vdd vin1 vout1 vss
${prefix}1 vss vcont2 n6 vdd ${pmos} ${mir}
${prefix}2 vout1 vin1 n7 vdd ${pmos} ${mir}
${prefix}3 vout1 vin1 n6 vss ${nmos} ${width}
${prefix}4 vdd vcont1 n7 vss ${nmos} ${width}
.ends blk_at_0773
