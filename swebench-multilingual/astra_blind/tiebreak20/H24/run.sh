cat > /tmp/x.php <<'P'
<?php require '/testbed/vendor/autoload.php'; use PhpOffice\PhpSpreadsheet\{Spreadsheet,Worksheet\Table};
$s=new Spreadsheet();$w=$s->getActiveSheet();$w->fromArray([['B','R'],['EK',null],['VE',null],['zz',null]]);$t=new Table('A1:B4','Tb');$w->addTable($t);
foreach([2,3,4] as $r)$w->setCellValue("B$r",'=IF(Tb[[#This Row],[B]]="EK","E",(IF(Tb[[#This Row],[B]]="VE","V",(IF(Tb[[#This Row],[B]]="JK","J","ok")))))');
try{echo 'a ';foreach([2,3,4] as $r)echo $w->getCell("B$r")->getCalculatedValue(),' ';echo "\n";}catch(\Throwable $e){echo 'raises ',substr($e->getMessage(),0,120),"\n";}
P
php /tmp/x.php; cat > /tmp/y.php <<'P'
<?php require '/testbed/vendor/autoload.php'; use PhpOffice\PhpSpreadsheet\Calculation\Engine\Operands\Operand;
class Mine implements Operand{public static function fromParser(string $f,int $i,array $m):Operand{return new self;} public function value():string{return 'v';}} echo "b loads ",(new Mine)->value(),"\n";
P
php /tmp/y.php 2>&1 | head -3 | cut -c1-250
