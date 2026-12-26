* Adapted from Analog Circuits SKY130. analogtobi_0877, core. See docs/blocks.md.
.subckt blk_at_0877 vb1 vdd vin1 vout1 vss
${prefix}1 n5 vin1 vss vss ${nmos} ${width}
${prefix}2 vdd n7 vout1 vss ${nmos} ${width}
${prefix}3 n7 n7 n6 vss ${nmos} ${width}
${prefix}4 n7 vb1 vdd vdd ${pmos} ${mir}
${prefix}5 vss n5 vout1 vdd ${pmos} ${mir}
${prefix}6 n5 n5 n6 vdd ${pmos} ${mir}
R7 vout1 vss 10k
.ends blk_at_0877
