* Feed-forward capacitor bypasses the upper feedback resistor.
.subckt lead_feedback vref out bias vdd vss
${prefix}1 ref fb src vss ${nmos} ${inp}
${prefix}2 gate vref src vss ${nmos} ${inp}
${prefix}3 ref ref vdd vdd ${pmos} ${mir}
${prefix}4 gate ref vdd vdd ${pmos} ${mir}
${prefix}5 src bias vss vss ${nmos} ${tail}
${prefix}6 out gate vdd vdd ${pmos} ${drive} M=8
Rtop out fb 100k
Clead out fb 1p
Rbot fb vss 400k
Cgate gate vss 'ccpf*1p'
.ends lead_feedback
