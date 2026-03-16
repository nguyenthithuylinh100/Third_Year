using System;
using System.CodeDom;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace ConsoleApp01
{
    class SP
    {
        float a, b;
        public float A
        {
            get { return a; }
            set { a = value; }
        }
        public float B
        {
            get { return b; }
            set { b = value; }
        }
        public SP(float aa = 0, float bb = 0)
        {
            this.a = aa;
            this.b = bb;
        }
        public void nhap()
        {
            Console.Write("Nhap phan thuc: ");
            a = float.Parse(Console.ReadLine());
            Console.Write("Nhap phan ao: ");
            b = float.Parse(Console.ReadLine());
        }
        public void xuat()
        {
            if (b > 0) Console.WriteLine("{0}+{1}i", a, b);
            else if (b < 0) Console.WriteLine("{0}-{1}i", a, Math.Abs(b));
            else Console.WriteLine("{0}", a);
        }
    
        public ConsoleApp01.SP operator +(ConsoleApp01.SP x, ConsoleApp01.SP y)
        {
            ConsoleApp01.SP kq = new ConsoleApp01.SP();
            kq.a = x.a + y.a;
            kq.b = x.b + y.b;
            return kq;
        }
        public ConsoleApp01.SP tru(ConsoleApp01.SP x)
        {
            ConsoleApp01.SP kq = new ConsoleApp01.SP();
            kq.a = this.a - x.a;
            kq.b = this.b - x.b;
            return kq;
        }
        public ConsoleApp01.SP nhan(ConsoleApp01.SP x)
        {
            ConsoleApp01.SP kq = new ConsoleApp01.SP();
            kq.a = this.a * x.a - this.b * x.b;
            kq.b = this.a * x.b + this.b * x.a;
            return kq;
        }
        public ConsoleApp01.SP chia(ConsoleApp01.SP x)
        {
            ConsoleApp01.SP kq = new ConsoleApp01.SP();
            float denominator = x.a * x.a + x.b * x.b;
            if (denominator == 0)
            {
                Console.WriteLine("Khong the chia cho so phuc 0");
                return null;
            }
            kq.a = (this.a * x.a + this.b * x.b) / denominator;
            kq.b = (this.b * x.a - this.a * x.b) / denominator;
            return kq;
        }
        internal class SP
        {
            static void Main(string[] args)
            {
                ConsoleApp01.SP c1 = new ConsoleApp01.SP();
                ConsoleApp01.SP c2 = new ConsoleApp01.SP();
                ConsoleApp01.SP c3 = new ConsoleApp01.SP(2,6);
                Console.WriteLine("Nhap so phuc thu nhat: ");
                c1.nhap();
                Console.WriteLine("Nhap so phuc thu hai: ");
                c2.nhap();
                ConsoleApp01.SP kq = new ConsoleApp01.SP();
                kq = c1.cong(c2);
                c1.xuat();
                c2.xuat();
                Console.Write("Tong hai so phuc: c1 + c2 = ");
                kq.xuat();
                ConsoleApp01.SP kq2 = new ConsoleApp01.SP();
                kq2 = c1.tru(c2); 
                Console.Write("Hieu hai so phuc: c1 - c2 = ");
                kq2.xuat();
                ConsoleApp01.SP kq3 = new ConsoleApp01.SP();
                kq3 = c1.nhan(c2);
                Console.Write("Tich hai so phuc: c1*c2 = ");
                kq3.xuat();
                ConsoleApp01.SP kq4 = new ConsoleApp01.SP();
                kq4 = c1.nhan(c2);
                Console.Write("Tich hai so phuc: c1/c2 = ");
                kq4.xuat();
                Console.Write("KQ bieu thuc: (c1+c2)/(c1-c2)*c3 = ");
                ConsoleApp01.SP s=new ConsoleApp01.SP();
                s = ((c1.cong(c2)).chia(c1.tru(c2))).nhan(c3);
                s.xuat();
                Console.ReadLine();
            }
        }
    }
}
