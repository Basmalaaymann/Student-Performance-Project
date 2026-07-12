from  airflow import DAG
import pendulum
from datetime import datetime, timedelta
from airflow.providers.postgres.operators.postgres import PostgresOperator
from airflow.operators.empty import EmptyOperator


with DAG(
        "studentperformanceschema" , 
        description='this is dag for student performance Project include tables as students, scores , professors , sections', 
        start_date= pendulum.datetime(2026,7,9 , 7 , 30 , tz="Africa/Cairo") , 
        schedule= "*/5 * * * *" ,
        catchup=False ,
        dagrun_timeout= timedelta(minutes=45) ,
        tags=["students performance" , "daily"]
        ) as  dag:
        
        
                student_table= PostgresOperator(
                task_id = "student_table",
                postgres_conn_id= "postgres_conn",
                sql= '/sql/create_students_dim.sql'
                )
                scores_table =PostgresOperator(
                task_id = "scores_table",
                postgres_conn_id= "postgres_conn",
                sql= '/sql/create_scores_dim.sql'
                )
                
                sections_table =PostgresOperator(
                task_id = "sections_table",
                postgres_conn_id= "postgres_conn",
                sql= '/sql/create_sections_dim.sql'
                )
                
                professors_table =PostgresOperator(
                task_id = "professors_table",
                postgres_conn_id= "postgres_conn",
                sql= '/sql/create_professors_dim.sql'
                )
                
                time_table =PostgresOperator(
                                task_id = "time_table",
                                postgres_conn_id= "postgres_conn",
                                sql= '/sql/create_time_dim.sql'
                )
                
                
                start_pipeline = EmptyOperator(task_id="start_pipeline")
                end_pipeline = EmptyOperator(task_id="end_pipeline")
                start_pipeline >> [student_table, scores_table, sections_table, professors_table, time_table] >> end_pipeline