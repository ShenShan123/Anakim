* Adapted from Analog Circuits SKY130. analogtobi_0333, core. See docs/blocks.md.
.subckt blk_at_0333 vb1 vdd vin1 vin2 vout1 vss
${prefix}1 n8 n8 vss vss ${nmos} ${width}
${prefix}2 n7 n8 vss vss ${nmos} ${width}
${prefix}3 vout1 n7 vss vss ${nmos} ${width}
${prefix}4 n7 vin2 n6 vdd ${pmos} ${mir}
${prefix}5 n8 vin1 n6 vdd ${pmos} ${mir}
${prefix}6 n6 vb1 vdd vdd ${pmos} ${mir}
${prefix}7 vout1 vb1 vdd vdd ${pmos} ${mir}
.ends blk_at_0333
