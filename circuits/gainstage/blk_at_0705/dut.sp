* Adapted from Analog Circuits SKY130. analogtobi_0705, core. See docs/blocks.md.
.subckt blk_at_0705 ib1 vdd vin1 vin2 vout1 vss
${prefix}1 vout1 ib1 vdd vdd ${pmos} ${mir}
${prefix}2 n6 vin1 n10 n9 ${pmos} ${mir}
${prefix}3 n7 vin2 n10 n9 ${pmos} ${mir}
${prefix}4 n10 ib1 vdd vdd ${pmos} ${mir}
${prefix}5 ib1 ib1 vdd vdd ${pmos} ${mir}
${prefix}6 vout1 n7 vss vss ${nmos} ${width}
${prefix}7 n7 n6 vss vss ${nmos} ${width}
${prefix}8 n6 n6 vss vss ${nmos} ${width}
C9 n8 vout1 1p
R10 n7 n8 10k
.ends blk_at_0705
