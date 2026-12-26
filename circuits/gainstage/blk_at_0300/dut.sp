* Adapted from Analog Circuits SKY130. analogtobi_0300, core. See docs/blocks.md.
.subckt blk_at_0300 ib1 vb1 vdd vin1 vin2 vout1 vss
${prefix}1 n9 vin2 ib1 vss ${nmos} ${width}
${prefix}2 n8 vin1 ib1 vss ${nmos} ${width}
${prefix}3 n7 n7 vss vss ${nmos} ${width}
${prefix}4 vout1 n7 vss vss ${nmos} ${width}
${prefix}5 n9 vb1 vdd vdd ${pmos} ${mir}
${prefix}6 n8 vb1 vdd vdd ${pmos} ${mir}
${prefix}7 n7 n8 vdd vdd ${pmos} ${mir}
${prefix}8 vout1 n9 vdd vdd ${pmos} ${mir}
.ends blk_at_0300
