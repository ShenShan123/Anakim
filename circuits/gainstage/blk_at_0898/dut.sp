* Adapted from Analog Circuits SKY130. analogtobi_0898, core. See docs/blocks.md.
.subckt blk_at_0898 ib1 vb1 vdd vin1 vin2 vout1 vss
${prefix}1 n7 vin2 n10 vdd ${pmos} ${mir}
${prefix}2 n9 vin1 n10 vdd ${pmos} ${mir}
${prefix}3 vout1 ib1 vdd vdd ${pmos} ${mir}
${prefix}4 n10 ib1 vdd vdd ${pmos} ${mir}
${prefix}5 ib1 ib1 vdd vdd ${pmos} ${mir}
${prefix}6 n8 vb1 n7 vss ${nmos} ${width}
${prefix}7 vout1 n7 vss vss ${nmos} ${width}
${prefix}8 n7 n9 vss vss ${nmos} ${width}
${prefix}9 n9 n9 vss vss ${nmos} ${width}
C10 vout1 n8 1p
.ends blk_at_0898
