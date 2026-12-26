* Adapted from Analog Circuits SKY130. analogtobi_0884, core. See docs/blocks.md.
.subckt blk_at_0884 ib1 vdd vin1 vin2 vout1 vss
${prefix}1 n6 vin2 ib1 vdd ${pmos} ${mir}
${prefix}2 n7 vin1 ib1 vdd ${pmos} ${mir}
${prefix}3 vout1 n6 vss vss ${nmos} ${width}
${prefix}4 n6 n7 vss vss ${nmos} ${width}
${prefix}5 n7 n7 vss vss ${nmos} ${width}
C6 vout1 n6 1p
R7 vdd vout1 10k
.ends blk_at_0884
